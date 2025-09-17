import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/nav_bar_xicon.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<Register> {
  bool agreeToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBarXIcon(title: "Daftar Akun"),
      body: Stack(
        fit: StackFit.expand,
        children: [
          //* Background image
          Image.asset(
            "assets/bg_auth.webp",
            fit: BoxFit.cover,
          ),

          //* Blur effect
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              color: Colors.black.withOpacity(0.2),
            ),
          ),

          //* Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 30),

                  const Text(
                    "Daftar",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Silahkan isi detail informasi di bawah ini",
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),

                  //* Full Name field
                _buildTextField("Nama Lengkap", Icons.person_2_outlined, "Masukan nama lengkap"),
                const SizedBox(height: 16),

                  //* Email field
                  _buildTextField("Alamat Email", Icons.email_outlined, "Masukan alamat email"),
                  const SizedBox(height: 16),

                  //* Password field
                  _buildPasswordField(
                  "Password",
                  obscurePassword,
                  () => setState(() => obscurePassword = !obscurePassword),
                ),
                  const SizedBox(height: 16),

                  //* Confirm Password field
                  _buildPasswordField(
                    "Konfirmasi Password",
                    obscureConfirmPassword,
                    () => setState(() => obscureConfirmPassword = !obscureConfirmPassword),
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
                            text: "Saya setuju dengan Syarat dan ketentuan dan Kebijakan Privasi",
                            style: const TextStyle(color: Colors.white, fontSize: 12),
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
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {},
                      child: const Text(
                        "Daftar",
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
                      onPressed: () {},
                      icon: Image.asset("assets/icons_google.png", height: 22),
                      label: const Text(
                        "Google",
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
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
        ],
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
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
      ],
    );
  }

  Widget _buildPasswordField(String label, bool obscure, VoidCallback onToggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          obscureText: obscure,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
              onPressed: onToggle,
            ),
            hintText: "Masukan password",
            hintStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }
}