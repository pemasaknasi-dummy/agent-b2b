/// Helper class to create smart links that open the app if installed,
/// otherwise redirect to Google Play Store or App Store
class SmartLink {
  //* App package identifiers
  static const String androidPackageName = "id.travelbuddies.app";
  static const String iosBundleId = "com.travelbuddies.travelBuddiesApp";
  static const String iosAppStoreId = "6757420967";
  
  //* Store URLs (update with your actual store URLs)
  static const String playStoreUrl = "https://play.google.com/store/apps/details?id=$androidPackageName";
  static const String appStoreUrl = "https://apps.apple.com/id/app/travel-buddies/id$iosAppStoreId";
  
  //* Base domain for deep links
  static const String deepLinkDomain = "https://travelbuddies.co.id";
  static const String deepLinkStagingDomain = "https://banana.travelbuddies.co.id";

  //* Custom URL scheme
  static const String customScheme = "travelbuddies";
  
  static String createShareableLink(String path) {
    //* Use direct path for proper Android App Links / iOS Universal Links
    //* e.g., https://travelbuddies.co.id/trip/<slug>
    //* Android intercepts this via intent filter (autoVerify + assetlinks.json)
    //* Falls back to the website if app is not installed
    return "$deepLinkDomain$path";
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

