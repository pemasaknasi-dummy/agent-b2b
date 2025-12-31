import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class ForceUpdateService {
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=id.travelbuddies.app';
  static const String appStoreUrl = 'https://apps.apple.com/app/id<YOUR_APP_STORE_ID>'; // Replace with your App Store ID

  //* Add this constant for easy testing
  static const bool enableTestMode = true; //* Set to false for production

  //* Check if app needs update
  //* Returns: { needsUpdate: bool, isForced: bool, latestVersion: String, updateMessage: String }
  static Future<Map<String, dynamic>> checkForUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final platform = Platform.isAndroid ? "android" : "ios";

      debugPrint("Checking for update - Platform: $platform, Current Version: $currentVersion");

      final response = await ApiService.publicGet(
        "/versions/check",
        queryParameters: {
          "platform": platform,
          "currentVersion": currentVersion,
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint("Update check timeout - proceeding without update");
          throw TimeoutException("Update check timed out");
        },
      );

      if (response.statusCode != 200) {
        debugPrint("Update check failed with status: ${response.statusCode}");
        debugPrint("Response body: ${response.body}");
        return _noUpdate(currentVersion);
      }

      final responseBody = response.body;
      debugPrint("Update check raw response: $responseBody");

      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(responseBody);
        //* Handle both direct response and wrapped in 'data' field
        if (decoded is Map<String, dynamic>) {
          data = decoded.containsKey('data') && decoded['data'] is Map
              ? decoded['data'] as Map<String, dynamic>
              : decoded;
        } else {
          throw FormatException("Unexpected response format");
        }
      } catch (e) {
        debugPrint("Error parsing JSON response: $e");
        return _noUpdate(currentVersion);
      }

      debugPrint("Parsed update check data: $data");

      final needsUpdate = data['updateAvailable'] == true;
      final isForced =
          data['updateRequired'] == true || data['forceUpdate'] == true;

      return {
        'needsUpdate': needsUpdate,
        'isForced': isForced,
        'latestVersion': data['latestVersion']?.toString() ?? currentVersion,
        'currentVersion': currentVersion,
        'updateMessage':
            data['message']?.toString() ?? "Please update the application.",
      };
    } catch (e) {
      debugPrint("Error checking for update: $e");
      final info = await PackageInfo.fromPlatform();
      return _noUpdate(info.version);
    }
  }

  //* Open app store for update
  static Future<void> openStore() async {
    final platform = Platform.isAndroid ? playStoreUrl : appStoreUrl;
    final uri = Uri.parse(platform);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint("Could not launch store URL: $platform");
      }
    } catch (e) {
      debugPrint("Error opening store: $e");
    }
  }

  static Map<String, dynamic> _noUpdate(String version) {
    return {
      'needsUpdate': false,
      'isForced': false,
      'latestVersion': version,
      'currentVersion': version,
      'updateMessage': '',
    };
  }
}