import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class AuthService {
  static Timer? _refreshTimer;

  static Map<String, dynamic> _decodeJwt(String token) {
    final parts = token.split('.');
    if (parts.length != 3) throw Exception('Invalid token');
    final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    return jsonDecode(payload);
  }

  static Future<void> login(BuildContext context, String email, String password) async {
    final response = await ApiService.post("/auth/login", body: {
      "email": email,
      "password": password,
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data["token"];
      final refreshToken = data["refreshToken"];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("auth_token", token);
      await prefs.setString("refresh_token", refreshToken);

      //* Decode expiry from token
      final payload = _decodeJwt(token);
      final exp = payload['exp'] as int;
      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      await prefs.setString('token_expiry', expiryDate.toIso8601String());

      //* Schedule token refresh
      _scheduleTokenRefresh(context, expiryDate);

      Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
    } else {
      print("Login failed: ${response.body}");
    }
  }

  static void _scheduleTokenRefresh(BuildContext context, DateTime expiryDate) {
    _refreshTimer?.cancel();

    final now = DateTime.now();
    final refreshTime = expiryDate.subtract(const Duration(minutes: 1));
    final durationUntilRefresh = refreshTime.difference(now);

    if (durationUntilRefresh.isNegative) return;

    _refreshTimer = Timer(durationUntilRefresh, () async {
      final success = await ApiService.refreshTokenFlow();
      if (success) {
        final prefs = await SharedPreferences.getInstance();
        final newToken = prefs.getString("auth_token");
        if (newToken != null) {
          final payload = _decodeJwt(newToken);
          final exp = payload['exp'] as int;
          final newExpiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
          _scheduleTokenRefresh(context, newExpiryDate);
        }
      } else {
        //* If refresh fails, log out user
        await logout(context);
      }
    });
  }

  static Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _refreshTimer?.cancel();

    Navigator.pushNamedAndRemoveUntil(context, 'login', (_) => false);
  }

  static Future<void> deleteAccount(BuildContext context) async {
    try {
      final response = await ApiService.post("/users/delete");

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint("Account deleted successfully");

        //* Clear local auth state
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        _refreshTimer?.cancel();

        if (!context.mounted) return;

        //* Force logout & reset navigation
        Navigator.pushNamedAndRemoveUntil(
          context,
          'login',
          (_) => false,
        );
      } else {
        debugPrint("Delete account failed: ${response.body}");
        throw Exception("Failed to delete account");
      }
    } catch (e) {
      debugPrint("Delete account error: $e");
      rethrow;
    }
  }

  //* When app starts — call this once (from main.dart or splash)
  static Future<void> initializeAuth(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final expiryString = prefs.getString('token_expiry');

    if (token != null && expiryString != null) {
      final expiryDate = DateTime.parse(expiryString);
      _scheduleTokenRefresh(context, expiryDate);
    }
  }
}
