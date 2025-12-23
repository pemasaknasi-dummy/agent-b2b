import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/detail_order.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/order_cache_service.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginPageState();
}

class _LoginPageState extends State<Login> {
  String? emailError;
  String? passwordError;
  bool obscurePassword = true;
  bool isLoading = false;
  bool isGoogleLoading = false;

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
                      cachedPemesanData: orderData['pemesanData'] as Map<String, dynamic>?,
                      cachedParticipants: (orderData['participants'] as List?)
                          ?.map((e) => e as Map<String, dynamic>)
                          .toList(),
                      cachedTotalOrder: orderData['totalOrder'] as int?,
                    ),
                  ),
                );
                
                _showMessage("Data pesanan Anda telah dipulihkan", success: true);
              }
              return;
            }
          }
        } catch (e) {
          debugPrint("Error restoring order: $e");
          await OrderCacheService.clearOrderData();
        }
      }
    }
    
    //* Normal navigation if no pending order or error occurred
    if (mounted) {
      Navigator.pushReplacementNamed(context, "/");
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
            DateTime.now().add(const Duration(minutes: 15)).millisecondsSinceEpoch,
          );

          //* Store user ID safely
          final userId = data["data"]["id"];
          if (userId != null) {
            await prefs.setInt("userId", userId);
            print("User ID saved to local storage: $userId");
          } else {
            print("userId not found in response: ${data["data"]}");
          }

          _showMessage("Login berhasil!", success: true);
          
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
      _showMessage("Terjadi kesalahan: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> sendTokenToBackend(String idToken) async {
    final body = {
      "idToken": idToken,
    };
      
    final response = await ApiService.post("/auth/google", body: body);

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
          DateTime.now().add(const Duration(minutes: 15)).millisecondsSinceEpoch,
        );

        //* Store user ID safely
        final userId = data["data"]["id"];
        if (userId != null) {
          await prefs.setInt("userId", userId);
          print("User ID saved to local storage: $userId");
        } else {
          print("userId not found in response: ${data["data"]}");
        }

        _showMessage("Login berhasil!", success: true);
        
        //* Check for pending order and restore or navigate to home
        await _checkAndRestorePendingOrder();
      } else {
        _showMessage("Token tidak valid dari server");
      }
    } else {
      final error = jsonDecode(response.body);
      _showMessage("Login gagal: ${error["error"] ?? response.body}");
    }
  }

  Future<void> signInWithGoogle() async {
    setState(() => isGoogleLoading = true);

    try {
      //* Sign out first to ensure clean state
      await _googleSignIn.signOut();
      
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print("User canceled sign in");
        setState(() => isGoogleLoading = false);
        return;
      }
      
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Failed to get ID Token');
      }

      print("Got ID Token, sending to backend...");
      await sendTokenToBackend(idToken);
      // print("Successfully signed in and sent token ${idToken}");

    } catch (e) {
      print("Error: $e");
      _showMessage("Login gagal: ${e.toString()}");

    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMessage(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0XFF25A6DD),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Masuk Akun",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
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
        padding: EdgeInsets.only(top: 30),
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
                      children: [
                        Image.asset(
                          "assets/splash.png",
                          height: 140,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),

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
                            onTap: () => Navigator.pushNamed(context, "register"),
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
                        onTap: () => Navigator.pushNamed(context, "forgotPassword"),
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
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: isLoading || isGoogleLoading ? null : login,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Masuk",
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
                      Expanded(child: Divider(color: Colors.white.withOpacity(0.7))),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          "Atau masuk dengan",
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.white.withOpacity(0.7))),
                    ],
                  ),
                  const SizedBox(height: 20),

                  //* Google button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        backgroundColor: Color(0xffdeefff),
                      ),
                      onPressed: isLoading || isGoogleLoading ? null : signInWithGoogle,
                      icon: isGoogleLoading
                          ? const SizedBox(
                              width: 22, 
                              height: 22, 
                              child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.black)
                            )
                          : Image.asset("assets/icon_google.png", height: 22),
                      label: Text(
                        isGoogleLoading ? "Memproses..." : "Google",
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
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
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
