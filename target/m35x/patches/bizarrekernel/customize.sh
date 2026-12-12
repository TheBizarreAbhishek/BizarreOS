SKIPUNZIP=1

if [ -f "$WORK_DIR/kernel/boot.img" ] && [ -f "$MODPATH/Image" ]; then
    LOG_STEP_IN "- Repacking boot.img with BizarreKernel Clean"
    "$TOOLS_DIR/bin/mkbootimg" \
        --header_version 4 \
        --kernel "$MODPATH/Image" \
        --os_version "13.0.0" \
        --os_patch_level "2026-11" \
        -o "$WORK_DIR/kernel/boot.img.new"
    mv -f "$WORK_DIR/kernel/boot.img.new" "$WORK_DIR/kernel/boot.img"
    LOG_STEP_OUT
fi
