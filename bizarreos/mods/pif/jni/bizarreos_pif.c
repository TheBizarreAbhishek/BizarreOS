#define _GNU_SOURCE
#include <android/log.h>
#include <dlfcn.h>
#include <elf.h>
#include <link.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/system_properties.h>
#include <unistd.h>

#define LOG_TAG "BizarreOS_PIF_Native"
#define ALOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)

typedef void (*prop_cb_t)(void *cookie, const char *name, const char *value, uint32_t serial);
typedef void (*orig_read_cb_fn)(const prop_info *pi, prop_cb_t callback, void *cookie);
typedef int (*orig_prop_get_fn)(const char *name, char *value);
typedef void *(*orig_dlopen_fn)(const char *filename, int flags);
typedef void *(*orig_android_dlopen_ext_fn)(const char *filename, int flags, const void *extinfo);

static orig_read_cb_fn g_orig_read_cb = NULL;
static orig_prop_get_fn g_orig_prop_get = NULL;
static orig_dlopen_fn g_orig_dlopen = NULL;
static orig_android_dlopen_ext_fn g_orig_android_dlopen_ext = NULL;
static pthread_mutex_t g_hook_lock = PTHREAD_MUTEX_INITIALIZER;
static volatile int g_initialized = 0;

static void hook_all_modules(void);

struct prop_map_entry {
    const char *target_prop;
    const char *pif_prop;
};

static const struct prop_map_entry PROP_MAP[] = {
    {"ro.build.fingerprint", "persist.sys.pif.fingerprint"},
    {"ro.system.build.fingerprint", "persist.sys.pif.fingerprint"},
    {"ro.vendor.build.fingerprint", "persist.sys.pif.fingerprint"},
    {"ro.product.build.fingerprint", "persist.sys.pif.fingerprint"},
    {"ro.odm.build.fingerprint", "persist.sys.pif.fingerprint"},
    {"ro.bootimage.build.fingerprint", "persist.sys.pif.fingerprint"},
    {"ro.system_ext.build.fingerprint", "persist.sys.pif.fingerprint"},

    {"ro.product.model", "persist.sys.pif.model"},
    {"ro.product.system.model", "persist.sys.pif.model"},
    {"ro.product.vendor.model", "persist.sys.pif.model"},
    {"ro.product.product.model", "persist.sys.pif.model"},
    {"ro.product.odm.model", "persist.sys.pif.model"},
    {"ro.product.system_ext.model", "persist.sys.pif.model"},

    {"ro.product.manufacturer", "persist.sys.pif.manufacturer"},
    {"ro.product.system.manufacturer", "persist.sys.pif.manufacturer"},
    {"ro.product.vendor.manufacturer", "persist.sys.pif.manufacturer"},
    {"ro.product.product.manufacturer", "persist.sys.pif.manufacturer"},
    {"ro.product.odm.manufacturer", "persist.sys.pif.manufacturer"},

    {"ro.product.brand", "persist.sys.pif.brand"},
    {"ro.product.system.brand", "persist.sys.pif.brand"},
    {"ro.product.vendor.brand", "persist.sys.pif.brand"},
    {"ro.product.product.brand", "persist.sys.pif.brand"},
    {"ro.product.odm.brand", "persist.sys.pif.brand"},

    {"ro.product.name", "persist.sys.pif.product"},
    {"ro.product.system.name", "persist.sys.pif.product"},
    {"ro.product.vendor.name", "persist.sys.pif.product"},
    {"ro.product.product.name", "persist.sys.pif.product"},
    {"ro.product.odm.name", "persist.sys.pif.product"},

    {"ro.product.device", "persist.sys.pif.device"},
    {"ro.product.system.device", "persist.sys.pif.device"},
    {"ro.product.vendor.device", "persist.sys.pif.device"},
    {"ro.product.product.device", "persist.sys.pif.device"},
    {"ro.product.odm.device", "persist.sys.pif.device"},

    {"ro.build.id", "persist.sys.pif.id"},
    {"ro.system.build.id", "persist.sys.pif.id"},
    {"ro.build.version.incremental", "persist.sys.pif.incremental"},
    {"ro.system.build.version.incremental", "persist.sys.pif.incremental"},
    {"ro.build.version.release", "persist.sys.pif.release"},
    {"ro.system.build.version.release", "persist.sys.pif.release"},
    {"ro.build.version.security_patch", "persist.sys.pif.security_patch"},
    {"ro.vendor.build.security_patch", "persist.sys.pif.security_patch"},
    {"ro.product.first_api_level", "persist.sys.pif.first_api_level"},
    {"ro.board.first_api_level", "persist.sys.pif.first_api_level"},
    {"ro.board.api_level", "persist.sys.pif.first_api_level"},
    {NULL, NULL}
};

static int is_pif_enabled(void) {
    char buf[PROP_VALUE_MAX] = {0};
    if (!g_orig_prop_get) return 0;
    int len = g_orig_prop_get("persist.sys.bizarreos.pif", buf);
    if (len <= 0) return 1;
    return (strcmp(buf, "false") != 0 && strcmp(buf, "0") != 0);
}

static int get_spoof_value(const char *name, char *out_buf) {
    if (!name || !g_orig_prop_get || !is_pif_enabled()) return 0;
    for (int i = 0; PROP_MAP[i].target_prop != NULL; i++) {
        if (strcmp(name, PROP_MAP[i].target_prop) == 0) {
            int len = g_orig_prop_get(PROP_MAP[i].pif_prop, out_buf);
            if (len > 0 && strcmp(out_buf, "null") != 0) {
                return len;
            }
            return 0;
        }
    }
    return 0;
}

struct cb_wrapper_ctx {
    prop_cb_t orig_cb;
    void *orig_cookie;
};

static void wrapped_prop_callback(void *cookie, const char *name, const char *value, uint32_t serial) {
    struct cb_wrapper_ctx *ctx = (struct cb_wrapper_ctx *)cookie;
    char spoof[PROP_VALUE_MAX] = {0};
    if (get_spoof_value(name, spoof) > 0) {
        ctx->orig_cb(ctx->orig_cookie, name, spoof, serial);
        return;
    }
    ctx->orig_cb(ctx->orig_cookie, name, value, serial);
}

static void hooked_prop_read_callback(const prop_info *pi, prop_cb_t callback, void *cookie) {
    if (!g_orig_read_cb) return;
    if (!callback) {
        g_orig_read_cb(pi, callback, cookie);
        return;
    }
    struct cb_wrapper_ctx ctx = {
        .orig_cb = callback,
        .orig_cookie = cookie,
    };
    g_orig_read_cb(pi, wrapped_prop_callback, &ctx);
}

static int hooked_prop_get(const char *name, char *value) {
    if (!g_orig_prop_get) return 0;
    if (value) {
        char spoof[PROP_VALUE_MAX] = {0};
        int len = get_spoof_value(name, spoof);
        if (len > 0) {
            memcpy(value, spoof, (size_t)len + 1);
            return len;
        }
    }
    return g_orig_prop_get(name, value);
}

static void *hooked_dlopen(const char *filename, int flags) {
    void *ret = g_orig_dlopen ? g_orig_dlopen(filename, flags) : NULL;
    if (ret) hook_all_modules();
    return ret;
}

static void *hooked_android_dlopen_ext(const char *filename, int flags, const void *extinfo) {
    void *ret = g_orig_android_dlopen_ext ? g_orig_android_dlopen_ext(filename, flags, extinfo) : NULL;
    if (ret) hook_all_modules();
    return ret;
}

static int patch_got_slot(void **slot, void *new_fn) {
    if (!slot || *slot == new_fn) return 0;
    long page_size = sysconf(_SC_PAGESIZE);
    uintptr_t page = ((uintptr_t)slot) & ~(uintptr_t)(page_size - 1);
    if (mprotect((void *)page, (size_t)page_size, PROT_READ | PROT_WRITE) != 0) {
        return -1;
    }
    *slot = new_fn;
    return 0;
}

static inline uintptr_t resolve_elf_ptr(ElfW(Addr) val, ElfW(Addr) bias) {
    if (val == 0) return 0;
    return (val < bias) ? (uintptr_t)(bias + val) : (uintptr_t)val;
}

static void process_rel_table(const ElfW(Rela) *relas, size_t count, const ElfW(Sym) *symtab,
                              const char *strtab, ElfW(Addr) load_bias) {
    if (!relas || !symtab || !strtab) return;
    for (size_t i = 0; i < count; i++) {
        uint32_t r_type = ELF64_R_TYPE(relas[i].r_info);
        if (r_type != R_AARCH64_JUMP_SLOT && r_type != R_AARCH64_GLOB_DAT) continue;
        if (relas[i].r_offset == 0) continue;
        uint32_t sym_idx = ELF64_R_SYM(relas[i].r_info);
        const char *sym_name = strtab + symtab[sym_idx].st_name;
        void **slot = (void **)(load_bias + relas[i].r_offset);

        if (strcmp(sym_name, "__system_property_read_callback") == 0) {
            patch_got_slot(slot, (void *)hooked_prop_read_callback);
        } else if (strcmp(sym_name, "__system_property_get") == 0) {
            patch_got_slot(slot, (void *)hooked_prop_get);
        } else if (strcmp(sym_name, "dlopen") == 0) {
            patch_got_slot(slot, (void *)hooked_dlopen);
        } else if (strcmp(sym_name, "android_dlopen_ext") == 0) {
            patch_got_slot(slot, (void *)hooked_android_dlopen_ext);
        }
    }
}

static int phdr_callback(struct dl_phdr_info *info, size_t size, void *data) {
    (void)size;
    (void)data;
    if (!info->dlpi_name || info->dlpi_name[0] == '\0' || info->dlpi_addr == 0) return 0;
    if (strstr(info->dlpi_name, "libbizarreos_pif.so") != NULL ||
        strstr(info->dlpi_name, "vdso") != NULL ||
        strstr(info->dlpi_name, "/libc.so") != NULL ||
        strstr(info->dlpi_name, "/libdl.so") != NULL ||
        strstr(info->dlpi_name, "/linker64") != NULL) {
        return 0;
    }

    const ElfW(Dyn) *dyn = NULL;
    for (int i = 0; i < info->dlpi_phnum; i++) {
        if (info->dlpi_phdr[i].p_type == PT_DYNAMIC) {
            dyn = (const ElfW(Dyn) *)(info->dlpi_addr + info->dlpi_phdr[i].p_vaddr);
            break;
        }
    }
    if (!dyn) return 0;

    const ElfW(Sym) *symtab = NULL;
    const char *strtab = NULL;
    const ElfW(Rela) *jmprel = NULL;
    size_t pltrelsz = 0;
    const ElfW(Rela) *rela = NULL;
    size_t relasz = 0;
    int pltrel_type = 0;

    for (; dyn->d_tag != DT_NULL; dyn++) {
        switch (dyn->d_tag) {
            case DT_SYMTAB: symtab = (const ElfW(Sym) *)resolve_elf_ptr(dyn->d_un.d_ptr, info->dlpi_addr); break;
            case DT_STRTAB: strtab = (const char *)resolve_elf_ptr(dyn->d_un.d_ptr, info->dlpi_addr); break;
            case DT_JMPREL: jmprel = (const ElfW(Rela) *)resolve_elf_ptr(dyn->d_un.d_ptr, info->dlpi_addr); break;
            case DT_PLTRELSZ: pltrelsz = (size_t)dyn->d_un.d_val; break;
            case DT_PLTREL: pltrel_type = (int)dyn->d_un.d_val; break;
            case DT_RELA: rela = (const ElfW(Rela) *)resolve_elf_ptr(dyn->d_un.d_ptr, info->dlpi_addr); break;
            case DT_RELASZ: relasz = (size_t)dyn->d_un.d_val; break;
        }
    }

    if (pltrel_type == DT_RELA && jmprel && pltrelsz > 0) {
        process_rel_table(jmprel, pltrelsz / sizeof(ElfW(Rela)), symtab, strtab, info->dlpi_addr);
    }
    if (rela && relasz > 0) {
        process_rel_table(rela, relasz / sizeof(ElfW(Rela)), symtab, strtab, info->dlpi_addr);
    }
    return 0;
}

static void hook_all_modules(void) {
    pthread_mutex_lock(&g_hook_lock);
    dl_iterate_phdr(phdr_callback, NULL);
    pthread_mutex_unlock(&g_hook_lock);
}

__attribute__((constructor))
static void bizarreos_pif_init(void) {
    if (g_initialized) return;
    g_initialized = 1;

    g_orig_read_cb = (orig_read_cb_fn)dlsym(RTLD_DEFAULT, "__system_property_read_callback");
    g_orig_prop_get = (orig_prop_get_fn)dlsym(RTLD_DEFAULT, "__system_property_get");
    g_orig_dlopen = (orig_dlopen_fn)dlsym(RTLD_DEFAULT, "dlopen");
    g_orig_android_dlopen_ext = (orig_android_dlopen_ext_fn)dlsym(RTLD_DEFAULT, "android_dlopen_ext");

    hook_all_modules();
    ALOGI("Initialized native property hooks");
}
