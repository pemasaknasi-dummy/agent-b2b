import 'dart:async';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? appVersion;

  @override
  void initState() {
    super.initState();
    _initApp();
    loadVersion();
  }

  Future<void> loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    final parts = info.version.split('.');
    parts[2] = info.buildNumber;

    setState(() {
      appVersion = "V${parts.join('.')}";
    });
  }

  Future<void> _initApp() async {
    await ApiService.initializeAuth();
    await Future.delayed(const Duration(seconds: 2)); //* splash delay

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, "/");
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
              child: Image.asset(
                "assets/icon_splash_screen.webp",
                height: 230,
              ),
            ),

            //* Version text at the bottom
            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: FutureBuilder(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Text("Loading...");

                  final info = snapshot.data!;
                  final parts = info.version.split('.');

                  //* replace patch version with build number
                  parts[2] = info.buildNumber;

                  return Text(
                    "V${parts.join('.')}",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              )
            ),
          ],
        ),
      ),
    );
  }
}
