import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/detail_order.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/order_cache_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';
import 'package:travel_buddies_apps/pages/affiliate_home.dart';
import 'package:travel_buddies_apps/pages/affiliate.dart';

class Login extends StatefulWidget {
  final bool redirectToAffiliate;
  const Login({super.key, this.redirectToAffiliate = false});

  @override
  State<Login> createState() => _LoginPageState();
}

class _LoginPageState extends State<Login> {
  String? emailError;
  String? passwordError;
  bool obscurePassword = true;
  bool isLoading = false;
  bool isGoogleLoading = false;
  bool isAppleLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  //* Google Sign-In instances
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: Platform.isAndroid
        ? "37814036552-dbi80884dc3s7771d9l4ilc1laodeii3.apps.googleusercontent.com"
        : null,
  );

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  //* Generate nonce for Apple Sign-In security
  String generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  //* Generate SHA256 hash of the nonce
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  //* Helper method to check and restore pending order
  Future<void> _checkAndRestorePendingOrder() async {
    final hasPendingOrder = await OrderCacheService.hasPendingOrder();

    if (hasPendingOrder && mounted) {
      final orderData = await OrderCacheService.getOrderData();

      if (orderData != null) {
        try {
          //* Fetch the trip data
          final tripId = orderData['tripId'] as int;
          final response = await ApiService.get("/trips/$tripId");

          if (response.statusCode == 200) {
            final decoded = jsonDecode(response.body);
            final data = (decoded is Map<String, dynamic>)
                ? (decoded["data"] ?? decoded["item"] ?? decoded)
                : null;

            if (data is Map<String, dynamic>) {
              final trip = Trip.fromJson(data);

              //* Find the selected date
              AvailableDate? selectedDate;
              if (orderData['selectedDateId'] != null) {
                try {
                  selectedDate = trip.availableDates.firstWhere(
                    (date) => date.id == orderData['selectedDateId'],
                  );
                } catch (e) {
                  selectedDate = null;
                }
              }

              //* Clear the cache
              await OrderCacheService.clearOrderData();

              if (mounted) {
                //* Navigate back to DetailOrder with cached data
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailOrder(
                      trip: trip,
                      selectedDate: selectedDate,
                      cachedPemesanData:
                          orderData['pemesanData'] as Map<String, dynamic>?,
                      cachedParticipants: (orderData['participants'] as List?)
                          ?.map((e) => e as Map<String, dynamic>)
                          .toList(),
                      cachedTotalOrder: orderData['totalOrder'] as int?,
                    ),
                  ),
                );

                _showMessage(
                  "Data pesanan Anda telah dipulihkan",
                  success: true,
                );
              }
              return;
            }
          }
        } catch (e) {
          debugPrint("Error restoring order");
          await OrderCacheService.clearOrderData();
        }
      }
    }

    //* Normal navigation if no pending order or error occurred
    if (mounted) {
      if (widget.redirectToAffiliate) {
        await _handleAffiliateRedirect();
      } else {
        Navigator.pushReplacementNamed(context, "/");
      }
    }
  }

  Future<void> _handleAffiliateRedirect() async {
    try {
      final response = await ApiService.get("/affiliate/applications/me");

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body is Map && body.containsKey("data")
            ? body["data"]
            : body;
        final String status =
            (data is Map ? (data["status"] ?? "") : "").toString().toLowerCase();

        if (!mounted) return;

        if (status == "approved") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const AffiliateHome(isApproved: true),
            ),
          );
        } else if (status == "pending") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const AffiliateHome(isApproved: false),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const Affiliate()),
          );
        }
      } else {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Affiliate()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Affiliate()),
      );
    }
  }

  Future<void> login() async {
    setState(() {
      emailError = null;
      passwordError = null;
    });

    if (emailController.text.isEmpty) {
      setState(() => emailError = "Email wajib diisi");
    }

    if (passwordController.text.isEmpty) {
      setState(() => passwordError = "Password wajib diisi");
    }

    if (emailError != null || passwordError != null) return;

    setState(() => isLoading = true);

    try {
      final body = {
        "email": emailController.text.trim(),
        "password": passwordController.text,
        "fromApp": true,
      };

      final response = await ApiService.post("/auth/login", body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data["token"];
        final refreshToken = data["refreshToken"];

        if (token != null && refreshToken != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("auth_token", token);
          await prefs.setString("refresh_token", refreshToken);
          await prefs.setInt(
            "token_expiry",
            DateTime.now()
                .add(const Duration(minutes: 15))
                .millisecondsSinceEpoch,
          );

          //* Store user ID safely
          final userId = data["data"]["id"];
          if (userId != null) {
            await prefs.setInt("userId", userId);
            debugPrint("User ID saved to local storage: $userId");
          } else {
            debugPrint("userId not found in response: ${data["data"]}");
          }

          //* Store affiliate status
          final isAffiliate = data["data"]?["isAffiliate"] == true;
          await prefs.setBool("isAffiliate", isAffiliate);

          AnalyticsService.logLogin(method: 'email');
          _showMessage("Login berhasil!", success: true);

          //* Fetch and save FCM Token
          try {
            final String? fcmToken = await FirebaseMessaging.instance
                .getToken();
            if (fcmToken != null) {
              await ApiService.saveFcmToken(fcmToken);
            }
          } catch (e) {
            debugPrint("Error saving FCM token on login: $e");
          }

          //* Check for pending order and restore or navigate to home
          await _checkAndRestorePendingOrder();
        } else {
          _showMessage("Token tidak valid dari server");
        }
      } else {
        final error = jsonDecode(response.body);
        _showMessage("Login gagal: ${error["error"] ?? response.body}");
      }
    } catch (e) {
      _showMessage("Terjadi kesalahan");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> sendTokenToBackend(
    String idToken, {
    bool isApple = false,
    Map<String, dynamic>? appleUserInfo,
  }) async {
    final endpoint = isApple ? "/auth/apple" : "/auth/google";

    Map<String, dynamic> body = {"idToken": idToken};

    //* Add Apple user info if provided
    if (isApple && appleUserInfo != null) {
      body["user"] = appleUserInfo;
    }

    try {
      final response = await ApiService.post(endpoint, body: body);

      if (response.statusCode == 200) {
        //* Try to parse JSON response
        dynamic data;
        try {
          data = jsonDecode(response.body);
        } catch (e) {
          debugPrint("Failed to parse JSON");
          _showMessage("Server mengembalikan response yang tidak valid");
          return;
        }

        final token = data["token"];
        final refreshToken = data["refreshToken"];

        if (token != null && refreshToken != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("auth_token", token);
          await prefs.setString("refresh_token", refreshToken);
          await prefs.setInt(
            "token_expiry",
            DateTime.now()
                .add(const Duration(minutes: 15))
                .millisecondsSinceEpoch,
          );

          //* Store user ID safely
          final userId = data["data"]?["id"];
          if (userId != null) {
            await prefs.setInt("userId", userId);
            debugPrint("User ID saved to local storage: $userId");
          } else {
            debugPrint("userId not found in response: ${data["data"]}");
          }

          //* Store affiliate status
          final isAffiliate = data["data"]?["isAffiliate"] == true;
          await prefs.setBool("isAffiliate", isAffiliate);

          AnalyticsService.logLogin(method: isApple ? "apple" : "google");
          _showMessage("Login berhasil!", success: true);

          //* Fetch and save FCM Token
          try {
            final String? fcmToken = await FirebaseMessaging.instance
                .getToken();
            if (fcmToken != null) {
              await ApiService.saveFcmToken(fcmToken);
            }
          } catch (e) {
            debugPrint("Error saving FCM token on login: $e");
          }

          //* Check for pending order and restore or navigate to home
          await _checkAndRestorePendingOrder();
        } else {
          _showMessage("Token tidak valid dari server");
        }
      } else {
        //* Handle error response
        String errorMessage = "Login gagal";

        try {
          final error = jsonDecode(response.body);
          errorMessage = error["error"] ?? error["message"] ?? response.body;
        } catch (e) {
          //* If response is not JSON, use raw body
          errorMessage = response.body.isNotEmpty
              ? "Login gagal: ${response.body}"
              : "Login gagal (Status ${response.statusCode})";
        }

        debugPrint("Login error: $errorMessage");
        _showMessage(errorMessage);
      }
    } catch (e) {
      debugPrint("Network or parsing error");
      _showMessage("Terjadi kesalahan");
    }
  }

  Future<void> signInWithGoogle() async {
    setState(() => isGoogleLoading = true);

    try {
      //* Sign out first to ensure clean state
      await _googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        debugPrint("User canceled sign in");
        setState(() => isGoogleLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Failed to get ID Token');
      }

      debugPrint("Got ID Token, sending to backend...");
      await sendTokenToBackend(idToken, isApple: false);
    } catch (e) {
      debugPrint("Error: $e");
      _showMessage("Login gagal");
    } finally {
      setState(() => isGoogleLoading = false);
    }
  }

  Future<void> signInWithApple() async {
    if (!Platform.isIOS) {
      _showMessage("Apple Sign-In hanya tersedia di perangkat iOS");
      return;
    }

    setState(() => isAppleLoading = true);

    try {
      //* Check if Apple Sign-In is available
      final isAvailable = await SignInWithApple.isAvailable();

      if (!isAvailable) {
        _showMessage("Apple Sign-In tidak tersedia di perangkat ini");
        setState(() => isAppleLoading = false);
        return;
      }

      //* Generate nonce for security
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);

      //* Request Apple Sign-In
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      debugPrint("Apple Sign-In successful");
      debugPrint("User ID: ${credential.userIdentifier}");
      debugPrint("Email: ${credential.email}");
      debugPrint("Given Name: ${credential.givenName}");
      debugPrint("Family Name: ${credential.familyName}");

      //* Get the identity token
      final identityToken = credential.identityToken;

      if (identityToken == null) {
        throw Exception('Failed to get Apple ID Token');
      }

      debugPrint("ID Token received: ${identityToken.substring(0, 50)}...");

      Map<String, dynamic>? userInfo;

      //* Apple only provides name on first sign-in
      if (credential.givenName != null || credential.familyName != null) {
        userInfo = {
          "name": {
            "firstName": credential.givenName ?? "",
            "lastName": credential.familyName ?? "",
          },
        };

        //* Optionally include email if available
        if (credential.email != null) {
          userInfo["email"] = credential.email;
        }

        debugPrint("User info prepared: $userInfo");
      } else {
        debugPrint(
          "No user info available (this is normal for returning users)",
        );
      }

      debugPrint("Sending to backend...");
      await sendTokenToBackend(
        identityToken,
        isApple: true,
        appleUserInfo: userInfo,
      );
    } catch (e) {
      debugPrint("Apple Sign-In Error");
      debugPrint("Error type");

      //* Handle user cancellation gracefully
      if (e.toString().contains('AuthorizationErrorCode.canceled')) {
        debugPrint("User canceled Apple Sign-In");
      } else if (e is FormatException) {
        _showMessage(
          "Format response dari server tidak valid. Cek backend logs.",
        );
      } else {
        _showMessage("Login dengan Apple gagal");
      }
    } finally {
      setState(() => isAppleLoading = false);
    }
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0XFF25A6DD),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Masuk Akun",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.black, size: 25),
              onPressed: () => Navigator.pushNamed(context, "/"),
            ),
          ),
        ),
      ),
      body: Container(
        padding: EdgeInsets.only(top: 10),
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0XFF25A6DD),
          image: DecorationImage(
            image: AssetImage("assets/bg_auth.webp"),
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            opacity: 0.2,
          ),
        ),

        //* Content
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 5),
                  //* Logo
                  Center(
                    child: Column(
                      children: [Image.asset("assets/splash.png", height: 140)],
                    ),
                  ),
                  const SizedBox(height: 20),

                  //* Email field
                  _buildTextField(
                    "Alamat Email",
                    Icons.email_outlined,
                    "Masukkan alamat email",
                    emailController,
                    errorText: emailError,
                  ),

                  const SizedBox(height: 16),

                  //* Password field
                  _buildPasswordField(
                    "Password",
                    obscurePassword,
                    passwordController,
                    () => setState(() => obscurePassword = !obscurePassword),
                    errorText: passwordError,
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      //* Register link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Belum punya akun? ",
                            style: TextStyle(color: Colors.white),
                          ),
                          GestureDetector(
                            onTap: () =>
                                Navigator.pushNamed(context, "register"),
                            child: const Text(
                              "Daftar",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      //* Forgot password link
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, "forgotPassword"),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            "Lupa Password?",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  //* Login button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0XFFFE5E00),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: isLoading || isGoogleLoading || isAppleLoading
                          ? null
                          : login,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Masuk Akun",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  //* Divider with text
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          "Atau masuk dengan",
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  //* Google Sign In
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Color(0xffdeefff),
                      ),
                      onPressed: isLoading || isGoogleLoading || isAppleLoading
                          ? null
                          : signInWithGoogle,
                      icon: isGoogleLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.0,
                                color: Colors.black,
                              ),
                            )
                          : Image.asset(
                              "assets/icons/icon_google.png",
                              height: 22,
                            ),
                      label: Text(
                        isGoogleLoading
                            ? "Memproses..."
                            : "Masuk dengan Google",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  //* Apple Sign In
                  if (Platform.isIOS)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          backgroundColor: Colors.black,
                        ),
                        onPressed:
                            isLoading || isGoogleLoading || isAppleLoading
                            ? null
                            : signInWithApple,
                        icon: isAppleLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.0,
                                  color: Colors.white,
                                ),
                              )
                            : Image.asset(
                                "assets/icons/icon_apple.png",
                                height: 25,
                              ),
                        label: Text(
                          isAppleLoading
                              ? "Memproses..."
                              : "Masuk dengan Apple",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    IconData icon,
    String hint,
    TextEditingController controller, {
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(icon),
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.black),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    errorText,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPasswordField(
    String label,
    bool obscure,
    TextEditingController controller,
    VoidCallback onToggle, {
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
              onPressed: onToggle,
            ),
            hintText: "Masukkan password",
            hintStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    errorText,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
