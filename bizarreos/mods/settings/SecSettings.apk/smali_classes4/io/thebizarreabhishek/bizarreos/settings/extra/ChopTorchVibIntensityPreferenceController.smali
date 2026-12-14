.class public Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;
.super Lcom/android/settings/core/BasePreferenceController;
.source "ChopTorchVibIntensityPreferenceController.java"

# interfaces
.implements Landroidx/preference/Preference$OnPreferenceChangeListener;


# static fields
.field private static final DEFAULT_SENSITIVITY:I = 0x5

.field private static final KEY_SENSITIVITY:Ljava/lang/String; = "bizarreos_chop_torch_vib_intensity"

.field private static final MAX_SENSITIVITY:I = 0xa

.field private static final MIN_SENSITIVITY:I = 0x1


# instance fields
.field public mPreference:Landroidx/preference/SeekBarPreference;


# direct methods
.method public constructor <init>(Landroid/content/Context;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lcom/android/settings/core/BasePreferenceController;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method

.method private getSavedSensitivity()I
    .locals 2

    iget-object p0, p0, Lcom/android/settingslib/core/AbstractPreferenceController;->mContext:Landroid/content/Context;

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    const-string v0, "bizarreos_chop_torch_vib_intensity"

    const/16 v1, 0x8

    invoke-static {p0, v0, v1}, Landroid/provider/Settings$System;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result p0

    const/4 v0, 0x1

    if-ge p0, v0, :cond_0

    move p0, v0

    :cond_0
    const/16 v0, 0xa

    if-le p0, v0, :cond_1

    move p0, v0

    :cond_1
    return p0
.end method

.method private updateSummary(I)V
    .locals 2

    iget-object v0, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    if-nez v0, :cond_0

    return-void

    :cond_0
    invoke-static {p1}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x1

    if-ne p1, v1, :cond_1

    const-string v0, "1 (Low)"

    goto :goto_0

    :cond_1
    const/16 v1, 0x8

    if-ne p1, v1, :cond_2

    const-string v0, "8 (Default)"

    goto :goto_0

    :cond_2
    const/16 v1, 0xa

    if-ne p1, v1, :cond_3

    const-string v0, "10 (High)"

    :cond_3
    :goto_0
    iget-object p0, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    invoke-virtual {p0, v0}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    return-void
.end method


# virtual methods
.method public displayPreference(Landroidx/preference/PreferenceScreen;)V
    .locals 2

    invoke-super {p0, p1}, Lcom/android/settings/core/BasePreferenceController;->displayPreference(Landroidx/preference/PreferenceScreen;)V

    const-string v0, "bizarreos_chop_torch_vib_intensity"

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceGroup;->findPreference(Ljava/lang/CharSequence;)Landroidx/preference/Preference;

    move-result-object p1

    check-cast p1, Landroidx/preference/SeekBarPreference;

    iput-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    if-eqz p1, :cond_0

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Landroidx/preference/SeekBarPreference;->setMin(I)V

    iget-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    const/16 v1, 0xa

    invoke-virtual {p1, v1}, Landroidx/preference/SeekBarPreference;->setMax(I)V

    iget-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    iput-boolean v0, p1, Landroidx/preference/SeekBarPreference;->mUpdatesContinuously:Z

    invoke-direct {p0}, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->getSavedSensitivity()I

    move-result p1

    iget-object v1, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    invoke-virtual {v1, p1, v0}, Landroidx/preference/SeekBarPreference;->setValueInternal(IZ)V

    invoke-direct {p0, p1}, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->updateSummary(I)V

    iget-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    invoke-virtual {p1, p0}, Landroidx/preference/Preference;->setOnPreferenceChangeListener(Landroidx/preference/Preference$OnPreferenceChangeListener;)V

    iget-object p0, p0, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->mPreference:Landroidx/preference/SeekBarPreference;

    invoke-static {p0, v0}, Landroidx/preference/SecPreferenceUtils;->applySummaryColor(Landroidx/preference/Preference;Z)V

    :cond_0
    return-void
.end method

.method public getAvailabilityStatus()I
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic getBackgroundWorkerClass()Ljava/lang/Class;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public getBackupKeys()Ljava/util/List;
    .locals 0

    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/util/ArrayList;-><init>()V

    return-object p0
.end method

.method public bridge synthetic getIntentFilter()Landroid/content/IntentFilter;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getLaunchIntent()Landroid/content/Intent;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getSliceHighlightMenuRes()I
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic getStatusText()Ljava/lang/String;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getValue()Lcom/samsung/android/settings/cube/ControlValue;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic hasAsyncUpdate()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic ignoreUserInteraction()V
    .locals 0

    return-void
.end method

.method public bridge synthetic isControllable()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic isPublicSlice()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic isSliceable()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic needUserInteraction(Ljava/lang/Object;)Lcom/samsung/android/settings/cube/CubeBuilder$ControlResult;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public onPreferenceChange(Landroidx/preference/Preference;Ljava/lang/Object;)Z
    .locals 2

    instance-of p1, p2, Ljava/lang/Integer;

    if-eqz p1, :cond_2

    check-cast p2, Ljava/lang/Integer;

    invoke-virtual {p2}, Ljava/lang/Integer;->intValue()I

    move-result p1

    const/4 p2, 0x1

    if-ge p1, p2, :cond_0

    move p1, p2

    :cond_0
    const/16 v0, 0xa

    if-le p1, v0, :cond_1

    move p1, v0

    :cond_1
    iget-object v0, p0, Lcom/android/settingslib/core/AbstractPreferenceController;->mContext:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "bizarreos_chop_torch_vib_intensity"

    invoke-static {v0, v1, p1}, Landroid/provider/Settings$System;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    invoke-direct {p0, p1}, Lio/thebizarreabhishek/bizarreos/settings/extra/ChopTorchVibIntensityPreferenceController;->updateSummary(I)V

    return p2

    :cond_2
    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic runDefaultAction()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic setValue(Lcom/samsung/android/settings/cube/ControlValue;)Lcom/samsung/android/settings/cube/CubeBuilder$ControlResult;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic useDynamicSliceSummary()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method
