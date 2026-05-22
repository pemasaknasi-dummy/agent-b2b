/// Helper class to create smart links that open the app if installed,
/// otherwise redirect to Google Play Store or App Store
class SmartLink {
  //* App package identifiers
  static const String androidPackageName = "id.travelbuddies.app";
  static const String iosBundleId = "com.travelbuddies.travelBuddiesApp";
  static const String iosAppStoreId = "6757420967";

  //* Store URLs (update with your actual store URLs)
  static const String playStoreUrl =
      "https://play.google.com/store/apps/details?id=$androidPackageName";
  static const String appStoreUrl =
      "https://apps.apple.com/id/app/travel-buddies/id$iosAppStoreId";

  //* Base domain for deep links
  static const String deepLinkDomain = "https://travelbuddies.co.id";
  static const String deepLinkStagingDomain =
      "https://banana.travelbuddies.co.id";

  //* Custom URL scheme
  static const String customScheme = "travelbuddies";

  static String createShareableLink(String path) {
    //* Use smart_link_redirect.html format so the website correctly reads
    //* the ?path= parameter and redirects to travelbuddies://trip/<slug>
    //* This works both when:
    //*   1. App receives the HTTPS URL directly (Universal Link) → extracts path param
    //*   2. Browser opens the page → smart_link_redirect.html JS opens travelbuddies://trip/<slug>
    return "$deepLinkStagingDomain/smart_link_redirect.html?path=$path";
  }

  static String createCustomSchemeLink(String path) {
    // Remove leading slash if present
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return "$customScheme://$cleanPath";
  }

  static String createAndroidAppLink(String path) {
    return "$deepLinkDomain$path";
  }

  static String createIOSUniversalLink(String path) {
    return "$deepLinkDomain$path";
  }

  /// Gets the Play Store URL
  static String getPlayStoreUrl() => playStoreUrl;

  /// Gets the App Store URL
  static String getAppStoreUrl() => appStoreUrl;

  /// Gets the web URL for a given path
  static String getWebUrl(String path) => "$deepLinkDomain$path";
}
