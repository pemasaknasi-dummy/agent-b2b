/// Helper class to create smart links that open the app if installed,
/// otherwise redirect to Google Play Store or App Store
class SmartLink {
  //* App package identifiers
  static const String androidPackageName = "id.travelbuddies.app";
  static const String iosBundleId = "id.travelbuddies.app";
  
  //* Store URLs (update with your actual store URLs)
  static const String playStoreUrl = "https://play.google.com/store/apps/details?id=$androidPackageName";
  static const String appStoreUrl = "https://apps.apple.com/app/id<YOUR_APP_STORE_ID>"; //* Replace with your App Store ID
  
  //* Base domain for deep links
  static const String deepLinkDomain = "https://travelbuddies.co.id";
  
  /// Creates a smart link for sharing that will:
  /// - Open the app if installed (via deep link)
  /// - Redirect to Play Store/App Store if not installed
  static String createSmartLink(String path) {
    //* Use a web URL that will handle the redirect logic
    //* This URL should point to a web page that:
    //* 1. Tries to open the app using intent:// (Android) or custom scheme (iOS)
    //* 2. Falls back to store if app doesn't open
    
    return "$deepLinkDomain$path";
  }
  
  /// Creates an Android intent URL that tries to open the app,
  /// with fallback to Play Store
  static String createAndroidIntentLink(String deepLinkPath) {
    final tripId = deepLinkPath.split('/').last;
    //* Android intent URL format: intent://path#Intent;scheme=https;package=package.name;S.browser_fallback_url=fallback_url;end
    return "intent://trip/$tripId#Intent;scheme=https;package=$androidPackageName;S.browser_fallback_url=${Uri.encodeComponent(playStoreUrl)};end";
  }
  
  /// Creates an iOS universal link (requires web server configuration)
  static String createIOSUniversalLink(String path) {
    return "$deepLinkDomain$path";
  }
  
  /// Creates a shareable link that works on both platforms
  /// Uses web URL that will handle platform detection and redirect
  /// The web page will:
  /// - Try to open the app if installed
  /// - Redirect to Play Store/App Store if not installed
  static String createShareableLink(String path) {
    //* This points to a web page that detects platform and redirects accordingly.
    //* The file exists in this repo at web/smart_link_redirect.html and should be deployed
    //* to your web root at: https://travelbuddies.co.id/smart_link_redirect.html
    return "$deepLinkDomain/smart_link_redirect.html?path=${Uri.encodeComponent(path)}";
  }
  
  /// Creates a custom URL scheme link (travelbuddies://trip/123)
  /// This works immediately without server configuration
  static String createCustomSchemeLink(String path) {
    final tripId = path.split('/').last;
    return "travelbuddies://trip/$tripId";
  }
}

