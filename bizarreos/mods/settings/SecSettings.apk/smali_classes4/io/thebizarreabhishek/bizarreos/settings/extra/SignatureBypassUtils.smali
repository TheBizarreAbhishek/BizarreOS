.class public Lio/thebizarreabhishek/bizarreos/settings/extra/SignatureBypassUtils;
.super Ljava/lang/Object;
.source "SignatureBypassUtils.java"


# static fields
.field private static final KEY_LIST:Ljava/lang/String; = "bizarreos_sig_bypass_list"


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static getApps(Landroid/content/Context;)Ljava/util/Set;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            ")",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    new-instance v0, Ljava/util/HashSet;

    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V

    if-nez p0, :cond_0

    return-object v0

    :cond_0
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    const-string v1, "bizarreos_sig_bypass_list"

    invoke-static {p0, v1}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_1

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, ","

    invoke-virtual {p0, v1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object p0

    invoke-interface {v0, p0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    :cond_1
    return-object v0
.end method

.method private static saveApps(Landroid/content/Context;Ljava/util/Set;I)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;I)V"
        }
    .end annotation

    if-nez p0, :cond_0

    return-void

    :cond_0
    const-string v0, ","

    invoke-static {v0, p1}, Ljava/lang/String;->join(Ljava/lang/CharSequence;Ljava/lang/Iterable;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    const-string v0, "bizarreos_sig_bypass_list"

    invoke-static {p0, v0, p1, p2}, Landroid/provider/Settings$Secure;->putStringForUser(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;I)Z

    return-void
.end method


# virtual methods
.method public addApp(Landroid/content/Context;Ljava/lang/String;I)V
    .locals 0

    if-eqz p2, :cond_0

    invoke-static {p1}, Lio/thebizarreabhishek/bizarreos/settings/extra/SignatureBypassUtils;->getApps(Landroid/content/Context;)Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0, p2}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    invoke-static {p1, p0, p3}, Lio/thebizarreabhishek/bizarreos/settings/extra/SignatureBypassUtils;->saveApps(Landroid/content/Context;Ljava/util/Set;I)V

    :cond_0
    return-void
.end method

.method public removeApp(Landroid/content/Context;Ljava/lang/String;I)V
    .locals 0

    if-eqz p2, :cond_0

    invoke-static {p1}, Lio/thebizarreabhishek/bizarreos/settings/extra/SignatureBypassUtils;->getApps(Landroid/content/Context;)Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0, p2}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z

    invoke-static {p1, p0, p3}, Lio/thebizarreabhishek/bizarreos/settings/extra/SignatureBypassUtils;->saveApps(Landroid/content/Context;Ljava/util/Set;I)V

    :cond_0
    return-void
.end method

.method public setApps(Landroid/content/Context;I)V
    .locals 0

    invoke-static {p1}, Lio/thebizarreabhishek/bizarreos/settings/extra/SignatureBypassUtils;->getApps(Landroid/content/Context;)Ljava/util/Set;

    move-result-object p0

    invoke-static {p1, p0, p2}, Lio/thebizarreabhishek/bizarreos/settings/extra/SignatureBypassUtils;->saveApps(Landroid/content/Context;Ljava/util/Set;I)V

    return-void
.end method
