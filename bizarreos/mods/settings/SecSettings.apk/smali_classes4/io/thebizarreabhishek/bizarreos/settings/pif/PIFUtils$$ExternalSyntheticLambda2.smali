.class public final synthetic Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Landroid/os/Handler;

.field public final synthetic f$1:Landroid/content/Context;

.field public final synthetic f$2:Landroidx/preference/Preference;

.field public final synthetic f$3:Z

.field public final synthetic f$4:I


# direct methods
.method public synthetic constructor <init>(Landroid/os/Handler;Landroid/content/Context;Landroidx/preference/Preference;ZI)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$0:Landroid/os/Handler;

    iput-object p2, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$1:Landroid/content/Context;

    iput-object p3, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$2:Landroidx/preference/Preference;

    iput-boolean p4, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$3:Z

    iput p5, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$4:I

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 4

    iget-object v0, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$0:Landroid/os/Handler;

    iget-object v1, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$1:Landroid/content/Context;

    iget-object v2, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$2:Landroidx/preference/Preference;

    iget-boolean v3, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$3:Z

    iget p0, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$$ExternalSyntheticLambda2;->f$4:I

    invoke-static {v0, v1, v2, v3, p0}, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils;->lambda$updatePIF$2(Landroid/os/Handler;Landroid/content/Context;Landroidx/preference/Preference;ZI)V

    return-void
.end method
