#!/usr/bin/env bash
# Copyright (c) 2026 BizarreOS
# SPDX-License-Identifier: GPL-3.0-or-later

# [
source "$SRC_DIR/scripts/utils/install_utils.sh" || exit 1

TARGET_ZIP=""
OUTPUT_FILE=""

PREPARE_SCRIPT()
{
    if [[ "$#" == 0 ]]; then
        PRINT_USAGE
        exit 1
    fi

    while [[ "$1" == "-"* ]]; do
        if [[ "$1" == "--output" ]] || [[ "$1" == "-o" ]]; then
            shift; OUTPUT_FILE="$1"
            if [[ "$OUTPUT_FILE" != *".tar"* ]]; then
                LOGE "Output file name must have \".tar\" or \".tar.md5\" extension"
                exit 1
            fi
        else
            LOGE "Unknown option: $1"
            exit 1
        fi
        shift
    done

    TARGET_ZIP="$1"
    if [ ! "$TARGET_ZIP" ]; then
        PRINT_USAGE
        exit 1
    elif [ ! -f "$TARGET_ZIP" ]; then
        LOGE "File not found: ${TARGET_ZIP//$SRC_DIR\//}"
        exit 1
    fi

    if [ ! "$OUTPUT_FILE" ]; then
        local TARGET_BUILD_INFO
        TARGET_BUILD_INFO="$(unzip -p "$TARGET_ZIP" "build_info.txt")" || exit 1

        OUTPUT_FILE="$OUT_DIR/BizarreOS_"
        OUTPUT_FILE+="$(grep "^version" <<< "$TARGET_BUILD_INFO" | cut -d "=" -f 2 -s)"
        OUTPUT_FILE+="_"
        OUTPUT_FILE+="$(date -d "@$(grep "^timestamp" <<< "$TARGET_BUILD_INFO" | cut -d "=" -f 2 -s)" "+%Y%m%d")"
        OUTPUT_FILE+="_"
        OUTPUT_FILE+="$(grep "^device" <<< "$TARGET_BUILD_INFO" | cut -d "=" -f 2 -s)"
        OUTPUT_FILE+="-ODIN.tar.md5"
    fi
}

PRINT_USAGE()
{
    echo "Usage: build_odin_tar [options] <target-files.zip>" >&2
    echo " -o, --output : Specify the output .tar.md5 path, defaults to $OUT_DIR" >&2
}

GET_SUPER_GROUP_SIZE()
{
    local GROUP_NAME
    GROUP_NAME="$(tr "[:lower:]" "[:upper:]" <<< "$TARGET_SUPER_GROUP_NAME")"

    local VAR="TARGET_${GROUP_NAME}_SIZE"

    _CHECK_NON_EMPTY_PARAM "$VAR" "${!VAR}" || exit 1

    echo "${!VAR}"
}
# ]

PREPARE_SCRIPT "$@"

WORK_STAGE="$TMP_DIR/odin_stage"
rm -rf "$WORK_STAGE"
mkdir -p "$WORK_STAGE"
trap 'rm -rf "$WORK_STAGE"' EXIT INT

LOG_STEP_IN "- Extracting images from target-files zip"
EVAL "unzip -q -j \"$TARGET_ZIP\" \"*.img\" -d \"$WORK_STAGE\"" || exit 1
rm -f "$WORK_STAGE/unsparse_super_empty.img"

DYN_PARTS=("system" "vendor" "product" "system_ext" "odm" "vendor_dlkm" "odm_dlkm" "system_dlkm")
LPMAKE_CMD="lpmake --metadata-size 65536 --super-name super --metadata-slots 2 --sparse"
LPMAKE_CMD+=" --device \"super:$TARGET_SUPER_PARTITION_SIZE\""
LPMAKE_CMD+=" --group \"$TARGET_SUPER_GROUP_NAME:$(GET_SUPER_GROUP_SIZE)\""

LOG "- Preparing dynamic partitions for super.img"
for p in "${DYN_PARTS[@]}"; do
    IMG="$WORK_STAGE/$p.img"
    if [ -f "$IMG" ]; then
        RAW_IMG="$WORK_STAGE/$p.raw.img"
        if simg2img "$IMG" "$RAW_IMG" 2>/dev/null; then
            rm -f "$IMG"
        else
            mv "$IMG" "$RAW_IMG"
        fi
        PART_SIZE="$(stat -c %s "$RAW_IMG")"
        LPMAKE_CMD+=" --partition \"$p:readonly:$PART_SIZE:$TARGET_SUPER_GROUP_NAME\""
        LPMAKE_CMD+=" --image \"$p=$RAW_IMG\""
    fi
done

LPMAKE_CMD+=" --output \"$WORK_STAGE/super.img\""

LOG "- Building sparse super.img"
EVAL "$LPMAKE_CMD" || exit 1
rm -f "$WORK_STAGE"/*.raw.img

if [ ! -f "$WORK_STAGE/vbmeta.img" ]; then
    LOG "- Generating disabled vbmeta.img"
    EVAL "avbtool make_vbmeta_image --flags 2 --padding_size 4096 --output \"$WORK_STAGE/vbmeta.img\"" || exit 1
fi

LOG "- Compressing Odin images with lz4"
for img in "$WORK_STAGE"/*.img; do
    [ -f "$img" ] || continue
    EVAL "lz4 -B6 --content-size --rm \"$img\" \"$img.lz4\"" || exit 1
done

LOG "- Creating $OUTPUT_FILE"
RAW_TAR="${OUTPUT_FILE%.md5}"
rm -f "$RAW_TAR" "$OUTPUT_FILE"
EVAL "tar -H ustar -C \"$WORK_STAGE\" -c -f \"$RAW_TAR\" \$(cd \"$WORK_STAGE\" && ls *.lz4)" || exit 1

if [[ "$OUTPUT_FILE" == *.md5 ]]; then
    (
        cd "$(dirname "$RAW_TAR")" || exit 1
        MD5_LINE="$(md5sum -t "$(basename "$RAW_TAR")")"
        printf '%s\n' "$MD5_LINE" >> "$(basename "$RAW_TAR")"
        mv "$(basename "$RAW_TAR")" "$(basename "$OUTPUT_FILE")"
    ) || exit 1
fi

LOG_STEP_OUT
exit 0
