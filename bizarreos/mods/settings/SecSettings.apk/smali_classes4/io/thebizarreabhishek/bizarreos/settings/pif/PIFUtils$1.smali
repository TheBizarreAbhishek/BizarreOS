.class Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;
.super Ljava/lang/Object;
.source "PIFUtils.java"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# instance fields
.field final synthetic val$context:Landroid/content/Context;

.field final synthetic val$preference:Landroidx/preference/Preference;

.field final synthetic val$selected:[I


# direct methods
.method constructor <init>([ILandroid/content/Context;Landroidx/preference/Preference;)V
    .locals 0

    iput-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$selected:[I

    iput-object p2, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$context:Landroid/content/Context;

    iput-object p3, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$preference:Landroidx/preference/Preference;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .locals 2

    if-ltz p2, :cond_0

    iget-object p0, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$selected:[I

    const/4 p1, 0x0

    aput p2, p0, p1

    return-void

    :cond_0
    const/4 p1, -0x2

    if-ne p2, p1, :cond_1

    iget-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$context:Landroid/content/Context;

    iget-object p2, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$preference:Landroidx/preference/Preference;

    iget-object p0, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$selected:[I

    const/4 v0, 0x0

    aget p0, p0, v0

    const/4 v0, 0x1

    invoke-static {p1, p2, v0, p0}, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils;->startFetch(Landroid/content/Context;Landroidx/preference/Preference;ZI)V

    return-void

    :cond_1
    const/4 p1, -0x1

    if-ne p2, p1, :cond_2

    iget-object p1, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$context:Landroid/content/Context;

    iget-object p0, p0, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils$1;->val$preference:Landroidx/preference/Preference;

    const/4 p2, 0x0

    invoke-static {p1, p0, p2, p2}, Lio/thebizarreabhishek/bizarreos/settings/pif/PIFUtils;->startFetch(Landroid/content/Context;Landroidx/preference/Preference;ZI)V

    :cond_2
    return-void
.end method
