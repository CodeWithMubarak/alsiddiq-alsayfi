/// Lightweight callback bridge so shared data services (`CatalogService`,
/// `SiteContentService`) can enforce admin write authorization without importing
/// `AdminAuthService` / `firebase_auth` into the public visitor storefront bundle.
class AdminSessionBridge {
  static bool Function() isAuthorizedProvider = () => false;
  static String? Function() actorProvider = () => null;

  static void register({
    required bool Function() isAuthorized,
    required String? Function() actor,
  }) {
    isAuthorizedProvider = isAuthorized;
    actorProvider = actor;
  }

  static bool get isAuthorized => isAuthorizedProvider();
  static String? get currentActor => actorProvider();
}
