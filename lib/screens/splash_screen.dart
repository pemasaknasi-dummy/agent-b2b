import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/pages/feedback_gate.dart';
import 'package:travel_buddies_apps/services/facebook_tracking_service.dart';
import 'package:travel_buddies_apps/services/force_update_service.dart';
import 'package:travel_buddies_apps/widgets/force_update_dialog.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? appVersion;
  bool _isCheckingUpdate = true;
  bool _isDisposed = false;
  bool blockedByForceUpdate = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initApp();
    });

    loadVersion();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform().timeout(
        const Duration(seconds: 3),
        onTimeout: () => throw TimeoutException('Version load timeout'),
      );
      if (!_isDisposed && mounted) {
        setState(() {
          appVersion = "V${info.version}";
        });
      }
    } catch (e) {
      debugPrint("Error loading version (debug safe)");
    }
  }

  Future<void> _requestNotificationPermission() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {

        final token = await messaging.getToken();
        debugPrint("FCM Token: $token");
      }
    } catch (e) {
      debugPrint("Notification permission error");
    }
  }

  //* Show native iOS ATT dialog — only once ever
  Future<void> _requestTrackingPermission() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alreadyShown = prefs.getBool('tracking_permission_shown') == true;
 
      if (alreadyShown) {
        return;
      }
 
      // Mark FIRST before calling the native dialog
      // so app kill during dialog won't re-show it
      await prefs.setBool('tracking_permission_shown', true);
 
      // This triggers the native iOS system dialog you see in the screenshot
      await FacebookTrackingService.requestTracking();
      debugPrint('ATT tracking permission requested');
    } catch (e) {
      debugPrint('Tracking permission error: $e');
    }
  }

  Future<void> _navigate() async {
    if (!mounted || _isDisposed) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const FeedbackGate()),
    );
  }

  Future<void> _initApp() async {
    try {
      if (kDebugMode && !ForceUpdateService.enableTestMode) {
        debugPrint("Skipping force update check (debug mode, test mode disabled)");
        if (!_isDisposed && mounted) {
          setState(() => _isCheckingUpdate = false);
        }
        await Future.delayed(const Duration(seconds: 2));
        await _requestTrackingPermission();
        await _navigate();
        return;
      }
 
      final updateInfo = await ForceUpdateService.checkForUpdate();
 
      if (!_isDisposed && mounted) {
        setState(() => _isCheckingUpdate = false);
      }
 
      if (!mounted || _isDisposed) return;
 
      final needsUpdate = updateInfo['needsUpdate'] as bool;
      final isForced = updateInfo['isForced'] as bool;
 
      if (needsUpdate) {
        blockedByForceUpdate = isForced;
        await showDialog(
          context: context,
          barrierDismissible: !isForced,
          builder: (_) => ForceUpdateDialog(
            currentVersion: updateInfo['currentVersion'] ?? 'Unknown',
            latestVersion: updateInfo['latestVersion'] ?? 'Unknown',
            message: updateInfo['updateMessage'] ?? 'Please update the application.',
            isForced: isForced,
          ),
        );
 
        if (isForced) {
          debugPrint("Force update required - blocking navigation");
          return;
        }
      }
 
      await _requestNotificationPermission();
      await Future.delayed(const Duration(seconds: 2));
 
      await _requestTrackingPermission();
      await _navigate();
    } catch (e, stackTrace) {
      debugPrint("Error in _initApp: $e");
      debugPrint("Stack trace: $stackTrace");
 
      if (!_isDisposed && mounted) {
        setState(() => _isCheckingUpdate = false);
      }
 
      try {
        await Future.delayed(const Duration(seconds: 2));
        await _requestTrackingPermission();
        await _navigate();
      } catch (navError) {
        debugPrint("Error during error recovery navigation: $navError");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0XFF25A6DD),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 40),

            //* Logo in the center
            Center(
              child: Column(
                children: [
                  Image.asset(
                    "assets/splash.png",
                    height: 230,
                  ),
                  if (_isCheckingUpdate) ...[
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Memeriksa update...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            //* Version text at the bottom
            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: appVersion != null
                  ? Text(
                      appVersion!,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}