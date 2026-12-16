APPLY_PATCH "system" "system/framework/framework.jar" \
    "$MODPATH/framework.jar/0001-Introduce-PlayIntegrityHooks.patch"
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali/android/app/Instrumentation.smali" "replace" \
    'newApplication(Ljava/lang/Class;Landroid/content/Context;)Landroid/app/Application;' \
    'return-object p0' \
    '    invoke-static {p1}, Lio/thebizarreabhishek/bizarreos/PlayIntegrityHooks;->setProps(Landroid/content/Context;)V\n\n    return-object p0' \
    > /dev/null
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali/android/app/Instrumentation.smali" "replace" \
    'newApplication(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Context;)Landroid/app/Application;' \
    'return-object p0' \
    '    invoke-static {p3}, Lio/thebizarreabhishek/bizarreos/PlayIntegrityHooks;->setProps(Landroid/content/Context;)V\n\n    return-object p0' \
    > /dev/null
APPLY_PATCH "system" "system/framework/services.jar" \
    "$MODPATH/services.jar/0001-Introduce-PlayIntegrityHooks.patch"

if [ ! -f "$APKTOOL_DIR/system/framework/framework.jar/smali_classes6/io/thebizarreabhishek/bizarreos/KeyboxImitationHooks.smali" ]; then
    SMALI_PATCH "system" "system/framework/framework.jar" \
        "smali_classes6/io/thebizarreabhishek/bizarreos/PlayIntegrityHooks.smali" "return" \
        'shouldBlockKeyAttestation()Z' 'true'
fi

if [ -f "$MODPATH/system/system/lib64/libbizarreos_pif.so" ]; then
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/lib64/libbizarreos_pif.so" 0 0 644 "u:object_r:system_lib_file:s0"
fi

# Android 17 ART blocks Field.set() on public static final fields; strip final on spoofed Build fields
python3 - "$APKTOOL_DIR" <<'PY'
import glob, os, re, sys

fw_dir = os.path.join(sys.argv[1], "system/framework/framework.jar")
build_fields = {"BRAND", "MANUFACTURER", "MODEL", "PRODUCT", "DEVICE", "FINGERPRINT", "ID", "TAGS", "TYPE", "BOARD", "HARDWARE", "BOOTLOADER", "DISPLAY"}
ver_fields = {"SECURITY_PATCH", "DEVICE_INITIAL_SDK_INT", "SEM_FIRST_SDK_INT", "RELEASE", "INCREMENTAL", "CODENAME"}

for fname, fields in [("Build.smali", build_fields), ("Build$VERSION.smali", ver_fields)]:
    for path in glob.glob(os.path.join(fw_dir, "smali*", "android/os", fname)):
        txt = open(path).read()
        out = []
        changed = 0
        for line in txt.splitlines(True):
            if line.startswith(".field public static final "):
                m = re.match(r"^\.field public static final .*?\b([A-Za-z0-9_]+):", line)
                if m and m.group(1) in fields:
                    line = line.replace(".field public static final ", ".field public static ", 1)
                    changed += 1
            out.append(line)
        if changed:
            open(path, "w").write("".join(out))
            print(f"Stripped final from {changed} fields in {path}")
PY
