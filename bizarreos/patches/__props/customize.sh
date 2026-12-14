# Property identifying the BizarreOS version
SET_PROP "system" "ro.bizarreos.version" "$ROM_VERSION"
EVAL "echo \"ro.bizarreos.version u:object_r:build_prop:s0 exact string\" >> \"$WORK_DIR/system/system/etc/selinux/plat_property_contexts\""

# Property identifying the BizarreOS build time
SET_PROP "system" "ro.bizarreos.timestamp" "$ROM_BUILD_TIMESTAMP"
EVAL "echo \"ro.bizarreos.timestamp u:object_r:build_prop:s0 exact string\" >> \"$WORK_DIR/system/system/etc/selinux/plat_property_contexts\""

# Property identifying the device codename BizarreOS is being built for
SET_PROP "system" "ro.bizarreos.device" "$TARGET_CODENAME"
EVAL "echo \"ro.bizarreos.device u:object_r:build_prop:s0 exact string\" >> \"$WORK_DIR/system/system/etc/selinux/plat_property_contexts\""

# Property identifying the BizarreOS build as a whole
# This bundles the properties which aren't already part of Android OS
# bizarreos/<ro.bizarreos.device>:<MAJOR.MINOR.PATCH from ro.bizarreos.version>/<8-digit commit hash from ro.bizarreos.version><.dirty>/<ro.bizarreos.timestamp>:<user/userdebug>/<release/test>-keys

# bizarreos header + the target codename
FINGERPRINT="bizarreos/${TARGET_CODENAME}:"

# version value is BizarreOS version
FINGERPRINT+="$(grep -o "^[0-9]\+\.[0-9]\+\.[0-9]\+" <<< "$ROM_VERSION")/"

# build ID value is the BizarreOS commit
FINGERPRINT+="$(cut -d "-" -f 2 <<< "$ROM_VERSION")"
# append .dirty if dirty
if grep -q -- "-dirty" <<< "$ROM_VERSION"; then
    FINGERPRINT+=".dirty/"
else
    FINGERPRINT+="/"
fi

# incremental value matching the BizarreOS build timestamp
FINGERPRINT+="${ROM_BUILD_TIMESTAMP}:"

# user/userdebug reflecting $DEBUG
if $DEBUG; then
    FINGERPRINT+="userdebug/"
else
    FINGERPRINT+="user/"
fi

# test-keys/release-keys for $ROM_IS_OFFICIAL
if $ROM_IS_OFFICIAL; then
    FINGERPRINT+="release-keys"
else
    FINGERPRINT+="test-keys"
fi

SET_PROP "system" "ro.bizarreos.fingerprint" "$FINGERPRINT"
EVAL "echo \"ro.bizarreos.fingerprint u:object_r:build_prop:s0 exact string\" >> \"$WORK_DIR/system/system/etc/selinux/plat_property_contexts\""

unset FINGERPRINT
