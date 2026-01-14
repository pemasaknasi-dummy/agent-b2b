import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  State<ResetPassword> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPassword> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  String? passwordError;
  String? confirmError;

  late String email;
  late String otp;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)!.settings.arguments as Map;
    email = args["email"];
    otp = args["otp"];
  }

  @override
  void dispose() {
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  bool isValidPassword(String password) {
    final regex = RegExp(
      r'^(?=.*[\d\W]).{8,}$'
    );
    return regex.hasMatch(password);
  }

  Future<void> _onResetPassword() async {
    setState(() {
      passwordError = null;
      confirmError = null;
    });

    final password = passwordController.text.trim();
    final confirm = confirmController.text.trim();

    if (password.isEmpty) {
      setState(() => passwordError = "Password wajib diisi");
      return;
    }
    if (!isValidPassword(password)) {
      setState(() => passwordError = "Password minimal 8 karakter dan mengandung angka atau simbol");
      return;
    }
    if (confirm.isEmpty) {
      setState(() => confirmError = "Konfirmasi password wajib diisi");
      return;
    }
    if (password != confirm) {
      setState(() => confirmError = "Password tidak cocok");
      return;
    }

    setState(() => isLoading = true);

    try {
      final body = {
        "email": email,
        "otp": otp,
        "newPassword": password,
      };
      print("body: $body");

      final response = await ApiService.post(
        "/auth/reset-password",
        body: body,
      );

      if (response.statusCode == 200) {
        _showMessage("Password berhasil direset", success: true);
        Navigator.pushNamedAndRemoveUntil(context, "login", (_) => false);
      } else {
        final data = jsonDecode(response.body);
        _showMessage(data["message"] ?? "Gagal reset password");
      }
    } catch (e) {
      _showMessage("Terjadi kesalahan: ${e.toString()}");
    }

    setState(() => isLoading = false);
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
        backgroundColor: const Color(0XFF25A6DD),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Buat Kata Sandi Baru",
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
              onPressed: () => Navigator.pushNamed(context, "login"),
            ),
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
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
          
          //* Content
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 15),

                      Text("Masukkan kata sandi baru kamu untuk bisa login kembali ke aplikasi Travel Buddies",
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 15)),
                      SizedBox(height: 25),

                      //* Password field
                      _buildPasswordField(
                        "Buat Password Baru",
                        obscurePassword,
                        () => setState(() => obscurePassword = !obscurePassword), 
                        _passwordFocus,
                        controller: passwordController,
                        errorText: passwordError,
                      ),
                      const SizedBox(height: 16),

                      //* Confirm Password field
                      _buildPasswordField(
                        "Konfirmasi Password Baru",
                        obscureConfirmPassword,
                        () => setState(() => obscureConfirmPassword = !obscureConfirmPassword),
                        _confirmFocus,
                        controller: confirmController,
                        errorText: confirmError,
                      ),
                      const SizedBox(height: 16),

                      //* Reset button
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
                          onPressed: isLoading ? null : _onResetPassword,
                          child: isLoading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text(
                                  "Reset Password",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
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
        ),
      ),
    );
  }

  Widget _buildPasswordField(
    String label,
    bool obscure,
    VoidCallback onToggle,
    FocusNode focusNode, {
      required TextEditingController controller,
      String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          focusNode: focusNode,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade50,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
              onPressed: onToggle,
            ),
            hintText: "Masukan password baru",
            hintStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.black),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300)
            ),
            errorText: errorText,
            errorStyle: const TextStyle(color: Colors.red, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
