SKIPUNZIP=1

DECODE_APK "system" "system/priv-app/SamsungCamera/SamsungCamera.apk"
DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"
DECODE_APK "system" "system/priv-app/SecSetupWizard_Global/SecSetupWizard_Global.apk"
DECODE_APK "system" "system/priv-app/SamsungSmartSuggestions/SamsungSmartSuggestions.apk"
DECODE_APK "system_ext" "priv-app/SystemUI/SystemUI.apk"

python3 - "$APKTOOL_DIR" <<'PY'
import glob
import os
import re
import sys

apktool = sys.argv[1]

def ensure_method(path, sig, body):
    txt = open(path).read()
    if sig not in txt:
        if not txt.endswith("\n"):
            txt += "\n"
        txt += "\n" + body.lstrip("\n")
        open(path, "w").write(txt)
        print(f"Added {sig} to {os.path.basename(path)}")

# 1. SamsungCamera x1/k.smali & x1/e.smali
cam_k = os.path.join(apktool, "system/priv-app/SamsungCamera/SamsungCamera.apk/smali_classes3/x1/k.smali")
if os.path.exists(cam_k):
    t = open(cam_k).read()
    pat = r"(:cond_1\s+)new-instance v0, Ljava/lang/IllegalArgumentException;.*?throw v0"
    if "sget-object v0, Lx1/k;->V8_0:Lx1/k;\n\n    return-object v0" not in t:
        t2, n = re.subn(pat, r"\1sget-object v0, Lx1/k;->V8_0:Lx1/k;\n\n    return-object v0", t, count=1, flags=re.S)
        assert n == 1, "Failed to patch SamsungCamera x1/k.smali"
        open(cam_k, "w").write(t2)
        print("Patched SamsungCamera x1/k.smali")

cam_e = os.path.join(apktool, "system/priv-app/SamsungCamera/SamsungCamera.apk/smali_classes3/x1/e.smali")
if os.path.exists(cam_e):
    t = open(cam_e).read()
    pat = r"(:cond_1\s+)new-instance p0, Landroid/content/res/Resources\$NotFoundException;.*?throw p0"
    if ":cond_1\n    goto :cond_3" not in t:
        t2, n = re.subn(pat, r"\1goto :cond_3", t, count=1, flags=re.S)
        assert n == 1, "Failed to patch SamsungCamera x1/e.smali"
        open(cam_e, "w").write(t2)
        print("Patched SamsungCamera x1/e.smali")

# 2. SecSettings stubs
sec_base = os.path.join(apktool, "system/priv-app/SecSettings/SecSettings.apk")
for f in glob.glob(sec_base + "/smali*/com/samsung/android/settings/usefulfeature/UsefulfeatureUtils.smali"):
    ensure_method(f, ".method public static getVideoEnhanceAppInfo(Landroid/content/Context;)Ljava/lang/String;", """
.method public static getVideoEnhanceAppInfo(Landroid/content/Context;)Ljava/lang/String;
    .locals 1

    const/4 v0, 0x0

    return-object v0
.end method
""")
    ensure_method(f, ".method public static setVideoEnhanceAppInfo(Landroid/content/Context;Ljava/lang/String;)V", """
.method public static setVideoEnhanceAppInfo(Landroid/content/Context;Ljava/lang/String;)V
    .locals 0

    return-void
.end method
""")

for f in glob.glob(sec_base + "/smali*/com/samsung/android/settings/security/SecurityUtils.smali"):
    ensure_method(f, ".method public static isDisableScreenForDisplayFingerprint(Landroid/content/Context;)V", """
.method public static isDisableScreenForDisplayFingerprint(Landroid/content/Context;)V
    .locals 0

    return-void
.end method
""")

for f in glob.glob(sec_base + "/smali*/com/samsung/android/settings/biometrics/fingerprint/FingerprintSettingsUtils.smali"):
    ensure_method(f, ".method public static isSupportFingerprintAlwaysOn()V", """
.method public static isSupportFingerprintAlwaysOn()V
    .locals 0

    return-void
.end method
""")
    ensure_method(f, ".method public static isSupportFingerprintAlwaysOnType()V", """
.method public static isSupportFingerprintAlwaysOnType()V
    .locals 0

    return-void
.end method
""")
    ensure_method(f, ".method public static isSupportFingerprintScreenOffIconAod()Z", """
.method public static isSupportFingerprintScreenOffIconAod()Z
    .locals 1

    const/4 v0, 0x0

    return v0
.end method
""")
    ensure_method(f, ".method public static getFingerprintScreenOffIconAodDbValue(Landroid/content/Context;I)I", """
.method public static getFingerprintScreenOffIconAodDbValue(Landroid/content/Context;I)I
    .locals 0

    const/4 p0, 0x0

    return p0
.end method
""")
    ensure_method(f, ".method public static getFingerprintLockIconValue(Landroid/content/Context;I)I", """
.method public static getFingerprintLockIconValue(Landroid/content/Context;I)I
    .locals 0

    const/4 p0, 0x0

    return p0
.end method
""")
    ensure_method(f, ".method public static getFingerprintEffectValue(Landroid/content/Context;I)Z", """
.method public static getFingerprintEffectValue(Landroid/content/Context;I)Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method
""")

# 3. SystemUI fixes
sysui_base = os.path.join(apktool, "system_ext/priv-app/SystemUI/SystemUI.apk")
lsrune = os.path.join(sysui_base, "smali/com/android/systemui/LsRune.smali")
if os.path.exists(lsrune):
    t = open(lsrune).read()
    field = ".field public static final SECURITY_FINGERPRINT_IN_DISPLAY:Z = false"
    if field not in t:
        t = t.replace(".field public static final SECURITY_FINGERPRINT_IN_DISPLAY_NEW_ICON:Z",
                      field + "\n\n.field public static final SECURITY_FINGERPRINT_IN_DISPLAY_NEW_ICON:Z", 1)
        if field not in t:
            t += "\n" + field + "\n"
        open(lsrune, "w").write(t)
        print("Added SECURITY_FINGERPRINT_IN_DISPLAY to LsRune.smali")

kum = os.path.join(sysui_base, "smali/com/android/keyguard/KeyguardUpdateMonitor.smali")
if os.path.exists(kum):
    ensure_method(kum, ".method public final isDualDarInnerAuthRequired(I)Z", """
.method public final isDualDarInnerAuthRequired(I)Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method
""")
    ensure_method(kum, ".method public final isDualDarInnerAuthShowing()Z", """
.method public final isDualDarInnerAuthShowing()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method
""")

kabs = os.path.join(sysui_base, "smali/com/android/keyguard/KeyguardSecAbsKeyInputViewController.smali")
if os.path.exists(kabs):
    for idx in (200, 300, 400, 500):
        ensure_method(kabs, f".method public static synthetic access${idx}(Lcom/android/keyguard/KeyguardSecAbsKeyInputViewController;)Landroid/view/View;", f"""
.method public static synthetic access${idx}(Lcom/android/keyguard/KeyguardSecAbsKeyInputViewController;)Landroid/view/View;
    .locals 0

    iget-object p0, p0, Lcom/android/systemui/util/ViewController;->mView:Landroid/view/View;

    return-object p0
.end method
""")

kumi = os.path.join(sysui_base, "smali/com/android/keyguard/KeyguardSecUpdateMonitorImpl.smali")
if os.path.exists(kumi):
    t = open(kumi).read()
    pat = r"(    iget-object v14, v0, Lcom/android/keyguard/KeyguardSecUpdateMonitorImpl;->mFastUnlockController:Lcom/android/systemui/keyguard/KeyguardFastBioUnlockController;\s+invoke-static \{v14\}, Ljava/util/Objects;->requireNonNull\(Ljava/lang/Object;\)Ljava/lang/Object;\s+new-instance v15, Lcom/android/keyguard/KeyguardSecUpdateMonitorImpl\$\$ExternalSyntheticLambda15;\s+)invoke-direct \{v15, v3\}, (Lcom/android/keyguard/KeyguardSecUpdateMonitorImpl\$\$ExternalSyntheticLambda15;-><init>\(I\)V\s+iput-object v14, v15, Lcom/android/keyguard/KeyguardSecUpdateMonitorImpl\$\$ExternalSyntheticLambda15;->f\$0:Ljava/lang/Object;)"
    def repl(m):
        return m.group(1) + "const/16 v14, 0x9\n\n    invoke-direct {v15, v14}, " + m.group(2).replace("iput-object v14", "iget-object v14, v0, Lcom/android/keyguard/KeyguardSecUpdateMonitorImpl;->mFastUnlockController:Lcom/android/systemui/keyguard/KeyguardFastBioUnlockController;\n\n    iput-object v14")
    t2, n = re.subn(pat, repl, t, count=0)
    if n:
        open(kumi, "w").write(t2)
        print(f"Patched {n} Lambda15 classId=0x9 calls in KeyguardSecUpdateMonitorImpl.smali")

suo0 = os.path.join(sysui_base, "smali/com/android/keyguard/SecurityUtils$$ExternalSyntheticOutline0.smali")
if os.path.exists(suo0):
    ensure_method(suo0, ".method public static m(Ljava/lang/StringBuilder;ILjava/lang/String;ZLjava/lang/String;)V", """
.method public static m(Ljava/lang/StringBuilder;ILjava/lang/String;ZLjava/lang/String;)V
    .locals 0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {p0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0, p3}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p4, p0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method
""")
    ensure_method(suo0, ".method public static m(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZZ)Ljava/lang/String;", """
.method public static m(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZZ)Ljava/lang/String;
    .locals 1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method
""")

for sf in glob.glob(sysui_base + "/smali*/**/*.smali", recursive=True):
    st = open(sf).read()
    if "Lcom/android/systemui/keyguard/animator/EmergencyButton$$ExternalSyntheticOutline0;" in st:
        open(sf, "w").write(st.replace("Lcom/android/systemui/keyguard/animator/EmergencyButton$$ExternalSyntheticOutline0;", "Lcom/android/keyguard/EmergencyButton$$ExternalSyntheticOutline0;"))
        print(f"Fixed EmergencyButton Outline0 ref in {os.path.basename(sf)}")

# 4. SecSetupWizard_Global: set disclaimer header title (0x7f12027b) to BizarreOS
suw_pub = os.path.join(apktool, "system/priv-app/SecSetupWizard_Global/SecSetupWizard_Global.apk/res/values/public.xml")
if os.path.exists(suw_pub):
    m = re.search(r'<public type="string" name="([^"]+)" id="0x7f12027b"', open(suw_pub).read())
    if m:
        sname = m.group(1)
        for sf in glob.glob(os.path.join(apktool, "system/priv-app/SecSetupWizard_Global/SecSetupWizard_Global.apk/res/values*/strings.xml")):
            st = open(sf, encoding="utf-8").read()
            st2 = re.sub(rf'(<string name="{re.escape(sname)}"[^>]*>).*?(</string>)', r'\1BizarreOS\2', st, flags=re.S)
            if st2 != st:
                open(sf, "w", encoding="utf-8").write(st2)
        print(f"Updated SetupWizard header {sname} -> BizarreOS")

# 5. SamsungSmartSuggestions: fallback to normal filesDir when SecureStorage is unavailable
moneta_ss = glob.glob(os.path.join(apktool, "system/priv-app/SamsungSmartSuggestions/SamsungSmartSuggestions.apk/smali*/com/samsung/android/moneta/baseutils/securestorage/SecureStorageImpl.smali"))
for f in moneta_ss:
    t = open(f).read()
    t2, n1 = re.subn(
        r"\.method public final isSupported\$baseutils_release\(\)Z.*?\.end method",
        ".method public final isSupported$baseutils_release()Z\n    .locals 1\n\n    const/4 v0, 0x0\n\n    return v0\n.end method",
        t, count=1, flags=re.S
    )
    t2, n2 = re.subn(
        r"\.method public final isEnabled\$baseutils_release\(\)Z.*?\.end method",
        ".method public final isEnabled$baseutils_release()Z\n    .locals 1\n\n    const/4 v0, 0x0\n\n    return v0\n.end method",
        t2, count=1, flags=re.S
    )
    if n1 or n2:
        open(f, "w").write(t2)
        print(f"Patched SamsungSmartSuggestions SecureStorageImpl (isSupported={n1}, isEnabled={n2})")
PY

# Camera Pro floating_feature overrides (applied after __floating_feature)
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_LOG_VIDEO" "2"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_SUPPORT_AUTO_EXPOSURE_LIMIT" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_SUPPORT_PICTURE_SOFTENING" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_SUPPORT_VIDEO_SOFTENING" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR" "FALSE"

# Smooth 120Hz scroll/animation pacing (avoid 250ms mid-scroll drop to 60Hz)
SET_PROP "vendor" "ro.surface_flinger.set_idle_timer_ms" "1000"
SET_PROP "vendor" "ro.surface_flinger.set_touch_timer_ms" "1000"

# Disable SBWC in C2 decoder (fixes Gallery TextureView preview lag & SbwcDecompService decode failures)
SET_PROP "vendor" "vendor.debug.c2.sbwc.enable" "false"
