import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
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
      debugPrint("Error loading version (debug safe): $e");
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

      debugPrint(
        "Notification permission status: ${settings.authorizationStatus}",
      );

      if (settings.authorizationStatus ==
          AuthorizationStatus.authorized ||
          settings.authorizationStatus ==
          AuthorizationStatus.provisional) {

        final token = await messaging.getToken();
        debugPrint("FCM Token: $token");

        // TODO: send token to backend if needed
      }
    } catch (e) {
      debugPrint("Notification permission error: $e");
    }
  }

  Future<void> _initApp() async {
    try {
      await ApiService.initializeAuth();

      //* Skip force update check only if test mode is disabled AND in debug mode
      //* This allows testing force update in debug mode when enableTestMode is true
      if (kDebugMode && !ForceUpdateService.enableTestMode) {
        debugPrint("Skipping force update check (debug mode, test mode disabled)");
        if (!_isDisposed && mounted) {
          setState(() {
            _isCheckingUpdate = false;
          });
        }
        
        await Future.delayed(const Duration(seconds: 2));
        
        if (mounted && !_isDisposed) {
          Navigator.pushReplacementNamed(context, "/");
        }
        return;
      }
      
      debugPrint("Checking for force update...");
      final updateInfo = await ForceUpdateService.checkForUpdate();
      
      //* Check if widget is still mounted before setState
      if (!_isDisposed && mounted) {
        setState(() {
          _isCheckingUpdate = false;
        });
      }

      if (!mounted || _isDisposed) {
        debugPrint("Widget disposed, stopping initialization");
        return;
      }

      final needsUpdate = updateInfo['needsUpdate'] as bool;
      final isForced = updateInfo['isForced'] as bool;

      debugPrint("Update check result - needsUpdate: $needsUpdate, isForced: $isForced");

      if (needsUpdate) {
        blockedByForceUpdate = isForced;
        
        debugPrint("Showing force update dialog");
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

        //* If forced update, don't proceed to main screen
        if (isForced) {
          debugPrint("Force update required - blocking navigation");
          return;
        }
      }

      await _requestNotificationPermission();

      //* Add splash delay
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted || _isDisposed) {
        debugPrint("Widget disposed during delay, stopping navigation");
        return;
      }

      //* Navigate to main screen
      Navigator.pushReplacementNamed(context, "/");
      debugPrint("Navigation completed");
      
    } catch (e, stackTrace) {
      debugPrint("Error in _initApp: $e");
      debugPrint("Stack trace: $stackTrace");
      
      //* Always show UI even if update check fails
      if (!_isDisposed && mounted) {
        setState(() {
          _isCheckingUpdate = false;
        });
      }
      
      try {
        await Future.delayed(const Duration(seconds: 2));
        
        if (!_isDisposed && mounted) {
          debugPrint("Navigating to main screen after error recovery");
          Navigator.pushReplacementNamed(context, "/");
        }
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