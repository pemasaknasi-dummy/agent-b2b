import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPassword> {
  String? emailError;
  bool isLoading = false;

  bool isValidEmail(String email) {
    final emailRegex = RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+$");
    return emailRegex.hasMatch(email);
  }

  final TextEditingController emailController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    AnalyticsService.logViewForgotPassword();
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _onResetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() => emailError = "Email wajib diisi");
      return;
    }

    if (!isValidEmail(email)) {
      setState(() => emailError = "Format email tidak valid");
      return;
    }

    setState(() => emailError = null);
    setState(() => isLoading = true);

    //* Send API request
    try {
      final response = await ApiService.post(
        "/auth/forgot-password",
        body: {"email": email},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage("Kode OTP telah dikirim ke email Anda", success: true);

        //* Navigate to OTP page with email
        Navigator.pushNamed(
          context,
          "otp",
          arguments: {
            "email": email,
            "mode": "forgot-password"
          },
        );
       return; 
      } 
      
      //* FAILED → decode error body
      final data = jsonDecode(response.body);
      final message = data["message"]?.toString().toLowerCase() ?? "";

      //* 1) Email not found by status code
      if (response.statusCode == 404) {
        _showMessage("Email belum terdaftar");
        return;
      }

      //* 2) Email not found by message from backend
      if (message.contains("email") && message.contains("not") && message.contains("registered")) {
        _showMessage("Email belum terdaftar");
        return;
      }

      //* Other errors
      _showMessage(data["message"] ?? "Gagal mengirim OTP");
    } catch (e) {
      _showMessage("Terjadi kesalahan");
    } finally {
      setState(() => isLoading = false);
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
        backgroundColor: const Color(0XFF25A6DD),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Konfirmasi Email",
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

                      Text(
                        "Masukkan email Anda, kami akan kirim link untuk mengatur ulang password",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),

                      SizedBox(height: 20),

                      //* Email field
                      _buildTextField(
                        "Alamat Email",
                        Icons.email_outlined,
                        "Masukkan alamat email",
                        _emailFocus,
                        controller: emailController,
                        errorText: emailError,
                      ),
                      const SizedBox(height: 30),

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
                              ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                              : const Text("Reset Password", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white,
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

  Widget _buildTextField(
    String label,
    IconData icon,
    String hint,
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
          focusNode: focusNode,
          onChanged: (_) {
            if (emailError != null) {
              setState(() => emailError = null);
            }
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade50,
            prefixIcon: Icon(icon),
            hintText: hint,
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
            errorStyle: const TextStyle(
              color: Colors.red,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
