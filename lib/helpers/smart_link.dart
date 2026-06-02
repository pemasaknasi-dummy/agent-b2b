import 'package:flutter_dotenv/flutter_dotenv.dart';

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
  static const String deepLinkDomain = "https://tb-travelbuddies.co.id";
  static const String deepLinkStagingDomain =
      "https://banana-tb.travelbuddies.co.id";

  //* Custom URL scheme
  static const String customScheme = "travelbuddies";

  static String get currentDomain {
    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    if (baseUrl.contains('staging') ||
        baseUrl.contains('banana') ||
        baseUrl.contains('localhost') ||
        baseUrl.contains('10.0.2.2')) {
      return deepLinkStagingDomain;
    }
    return deepLinkDomain;
  }

  static String createShareableLink(String path) {
    return "$currentDomain$path";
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
