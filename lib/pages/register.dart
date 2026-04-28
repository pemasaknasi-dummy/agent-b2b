// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<Register> {
  String? fullNameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;
  bool agreeToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isGoogleLoading = false;
  bool isAppleLoading = false;

  bool isValidEmail(String email) {
    final emailRegex = RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+$");
    return emailRegex.hasMatch(email);
  }

  bool isValidPassword(String password) {
    final regex = RegExp(r'^(?=.*[\d\W]).{8,}$');
    return regex.hasMatch(password);
  }

  //* Controllers
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  //* Google Sign-In instances
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: Platform.isAndroid
        ? "37814036552-dbi80884dc3s7771d9l4ilc1laodeii3.apps.googleusercontent.com"
        : null,
  );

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

  Future<void> register() async {
    final String? baseUrl = dotenv.env['API_BASE_URL'];
    final url = "$baseUrl/auth/register";

    setState(() {
      fullNameError = null;
      emailError = null;
      passwordError = null;
      confirmPasswordError = null;
    });

    if (fullNameController.text.isEmpty) {
      setState(() => fullNameError = "Nama Depan wajib diisi");
    }

    if (emailController.text.isEmpty) {
      setState(() => emailError = "Alamat Email wajib diisi");
    } else if (!isValidEmail(emailController.text)) {
      setState(() => emailError = "Format Email tidak valid");
    } else {
      setState(() => emailError = null);
    }

    if (passwordController.text.isEmpty) {
      setState(() => passwordError = "Password wajib diisi");
    } else if (!isValidPassword(passwordController.text)) {
      setState(
        () => passwordError =
            "Password minimal 8 karakter dan mengandung angka atau simbol",
      );
    }

    if (confirmPasswordController.text.isEmpty) {
      setState(() => confirmPasswordError = "Confirm Password wajib diisi");
    } else if (confirmPasswordController.text != passwordController.text) {
      setState(
        () => confirmPasswordError =
            "Password dan konfirmasi password harus sama",
      );
    }

    if (fullNameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmPasswordError != null)
      return;

    if (!agreeToTerms) {
      _showMessage("Harap setujui syarat & ketentuan");
      return;
    }

    setState(() => isLoading = true);

    final body = {
      "email": emailController.text.trim(),
      "password": passwordController.text,
      "name": fullNameController.text.trim(),
      "role": 2,
      "fromApp": true,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      final data = jsonDecode(response.body);

      //* extract token safely
      final registrationToken = data["registrationToken"]?.toString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Todo: navigate to OTP page
        Navigator.pushNamed(
          context,
          "otp",
          arguments: {
            "email": emailController.text.trim(),
            "registrationToken": registrationToken,
          },
        );
        AnalyticsService.logSignUp(method: 'email');
        _showMessage("Registrasi berhasil", success: true);
      } else {
        final error = jsonDecode(response.body);
        _showMessage("Gagal: ${error["message"] ?? response.body}");
      }
    } catch (e) {
      _showMessage("Registrasi error");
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

          _showMessage("Login berhasil!", success: true);
          Navigator.pushReplacementNamed(context, "/");
        } else {
          _showMessage("Token tidak valid dari server");
        }
      } else {
        final error = jsonDecode(response.body);
        _showMessage("Login gagal: ${error["error"] ?? response.body}");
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
      debugPrint("Error sign in google");
      _showMessage("Login gagal");
    } finally {
      setState(() => isLoading = false);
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

      //* Handle user cancellation gracefully
      if (e.toString().contains('AuthorizationErrorCode.canceled')) {
        debugPrint("User canceled Apple Sign-In");
      } else if (e is FormatException) {
        _showMessage(
          "Format response dari server tidak valid. Cek backend logs.",
        );
      } else {
        _showMessage("Login dengan Apple gagal: ${e.toString()}");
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
          "Daftar Akun",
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
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0XFF25A6DD),
          image: const DecorationImage(
            image: AssetImage("assets/bg_auth.webp"),
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            opacity: 0.2,
          ),
        ),
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 30),

                  const Text(
                    "Daftar",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    "Silahkan isi detail informasi di bawah ini",
                    style: TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 20),

                  //* First Name field
                  _buildTextField(
                    "Nama Lengkap",
                    Icons.person_2_outlined,
                    "Masukkan nama lengkap",
                    fullNameController,
                    errorText: fullNameError,
                  ),

                  const SizedBox(height: 16),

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

                  const SizedBox(height: 16),

                  //* Confirm Password field
                  _buildPasswordField(
                    "Konfirmasi Password",
                    obscureConfirmPassword,
                    confirmPasswordController,
                    () => setState(
                      () => obscureConfirmPassword = !obscureConfirmPassword,
                    ),
                    errorText: confirmPasswordError,
                  ),

                  const SizedBox(height: 16),

                  //* Terms & Conditions
                  Row(
                    children: [
                      Checkbox(
                        value: agreeToTerms,
                        checkColor: Colors.blue,
                        activeColor: Colors.white,
                        side: const BorderSide(color: Colors.white, width: 2),
                        onChanged: (value) {
                          setState(() {
                            agreeToTerms = value ?? false;
                          });
                        },
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            text:
                                "Saya setuju dengan Syarat dan ketentuan dan Kebijakan Privasi",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  //* Register button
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
                          : register,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Daftar Akun",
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

                  const SizedBox(height: 30),

                  //* Login link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Sudah punya akun? ",
                        style: TextStyle(color: Colors.white),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, "login"),
                        child: const Text(
                          "Masuk",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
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
