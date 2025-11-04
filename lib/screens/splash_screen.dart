import 'dart:async';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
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
      backgroundColor: Colors.blue,
      body: Center(
        //* App Logo
        child: Image.asset(
          "assets/logo.webp",
          height: 350,
        ),
      ),
    );
  }
}
