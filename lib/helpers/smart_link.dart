/// Helper class to create smart links that open the app if installed,
/// otherwise redirect to Google Play Store or App Store
class SmartLink {
  //* App package identifiers
  static const String androidPackageName = "id.travelbuddies.app";
  static const String iosBundleId = "id.travelbuddies.app";
  static const String iosAppStoreId = "6757420967";
  
  //* Store URLs (update with your actual store URLs)
  static const String playStoreUrl = "https://play.google.com/store/apps/details?id=$androidPackageName";
  static const String appStoreUrl = "https://apps.apple.com/id/app/travel-buddies/id$iosAppStoreId";
  
  //* Base domain for deep links
  static const String deepLinkDomain = "https://travelbuddies.co.id";
  static const String deepLinkStagingDomain = "https://banana.travelbuddies.co.id";

  //* Custom URL scheme
  static const String customScheme = "travelbuddies";
  
  /// Creates a shareable link that works on both platforms
  /// 
  /// When user clicks the link:
  /// 1. If app is installed → Opens in app
  /// 2. If app not installed → Shows store button (Play Store/App Store)
  /// 3. Can also continue in browser
  /// 
  /// Example usage:
  /// ```dart
  /// final link = SmartLink.createShareableLink('/trip/snorkeling-di-peucang-ab37');
  /// Returns: https://banana.travelbuddies.co.id/smart_link_redirect.html?path=%2Ftrip%2Fsnorkeling-di-peucang-ab37
  /// ```
  static String createShareableLink(String path) {
    return "$deepLinkStagingDomain/smart_link_redirect.html?path=${Uri.encodeComponent(path)}";
  }
  
  /// Creates a custom URL scheme link (travelbuddies://trip/123)
  /// This works immediately without server configuration
  /// 
  /// Example:
  /// ```dart
  /// final link = SmartLink.createCustomSchemeLink('/trip/snorkeling-di-peucang-ab37');
  /// Returns: travelbuddies://trip/snorkeling-di-peucang-ab37
  /// ```
  static String createCustomSchemeLink(String path) {
    // Remove leading slash if present
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return "$customScheme://$cleanPath";
  }
  
  /// Creates an Android App Link (requires .well-known/assetlinks.json)
  /// 
  /// Example:
  /// ```dart
  /// final link = SmartLink.createAndroidAppLink('/trip/snorkeling-di-peucang-ab37');
  /// // Returns: https://banana.travelbuddies.co.id/trip/snorkeling-di-peucang-ab37
  /// ```
  static String createAndroidAppLink(String path) {
    return "$deepLinkDomain$path";
  }
  
  /// Creates an iOS Universal Link (requires .well-known/apple-app-site-association)
  /// 
  /// Example:
  /// ```dart
  /// final link = SmartLink.createIOSUniversalLink('/trip/snorkeling-di-peucang-ab37');
  /// Returns: https://banana.travelbuddies.co.id/trip/snorkeling-di-peucang-ab37
  /// ```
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

