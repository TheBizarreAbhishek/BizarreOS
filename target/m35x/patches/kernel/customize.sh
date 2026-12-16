if [ ! -f "$WORK_DIR/kernel/boot.img" ]; then
    ABORT "File not found: ${WORK_DIR//$SRC_DIR\//}/kernel/boot.img"
fi

KERNEL_API_URL="https://api.github.com/repos/TheBizarreAbhishek/android_kernel_samsung_s5e8835/releases/latest"
KERNEL_URL="$(curl -fsSL "$KERNEL_API_URL" | grep -oE '"browser_download_url":[[:space:]]*"[^"]*bizarrekernel-clean-[^"]*\.zip"' | head -n 1 | cut -d'"' -f4)"
if [ -z "$KERNEL_URL" ]; then
    ABORT "Failed to resolve clean Bizarre Kernel download URL from GitHub Releases"
fi

LOG "- Fetching clean Bizarre Kernel ($(basename "$KERNEL_URL"))"

if [ -d "$TMP_DIR" ]; then
    EVAL "rm -rf \"$TMP_DIR\""
fi
EVAL "mkdir -p \"$TMP_DIR\""
EVAL "curl -fsSL \"$KERNEL_URL\" -o \"$TMP_DIR/kernel.zip\"" || exit 1
EVAL "cp -a \"$WORK_DIR/kernel/boot.img\" \"$TMP_DIR/boot.img\""

MKBOOTIMG_ARGS="$(unpack_bootimg --boot_img "$TMP_DIR/boot.img" --out "$TMP_DIR/out" --format mkbootimg 2>&1)"
if [ ! -f "$TMP_DIR/out/kernel" ]; then
    ABORT "Failed to extract boot.img\n\n$MKBOOTIMG_ARGS"
fi

LOG "- Replacing kernel Image in boot.img"
EVAL "unzip -p \"$TMP_DIR/kernel.zip\" Image > \"$TMP_DIR/out/kernel\"" || exit 1
if [[ "$(LC_ALL=C file -b "$TMP_DIR/out/kernel")" != "Linux kernel ARM64"* ]]; then
    ABORT "Downloaded kernel Image is invalid\n\n$(LC_ALL=C file -b "$TMP_DIR/out/kernel")"
fi

LOG "- Repacking boot.img"
EVAL "mkbootimg $MKBOOTIMG_ARGS -o \"$TMP_DIR/new-boot.img\"" || exit 1
echo -n "SEANDROIDENFORCE" >> "$TMP_DIR/new-boot.img"
EVAL "mv -f \"$TMP_DIR/new-boot.img\" \"$WORK_DIR/kernel/boot.img\""

EVAL "rm -rf \"$TMP_DIR\""
unset KERNEL_API_URL KERNEL_URL MKBOOTIMG_ARGS
