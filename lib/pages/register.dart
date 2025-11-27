import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<Register> {
  String? nameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;
  bool agreeToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  bool isValidEmail(String email) {
    final emailRegex = RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+$");
    return emailRegex.hasMatch(email);
  }

  bool isValidPassword(String password) {
    final passwordRegex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#\$%\^&\*]).{8,}$'
    );
    return passwordRegex.hasMatch(password);
  }


  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool isLoading = false;

  Future<void> register() async {
    final String? baseUrl = dotenv.env['API_BASE_URL'];
    final url = "$baseUrl/auth/register";

    setState(() {
      nameError = null;
      emailError = null;
      passwordError = null;
      confirmPasswordError = null;
    });

    if (nameController.text.isEmpty) {
      setState(() => nameError = "Nama Lengkap wajib diisi");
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
      setState(() => passwordError = "Password harus mengandung huruf besar, huruf kecil, angka, simbol, dan minimal 8 karakter");
    }

    if (confirmPasswordController.text.isEmpty) {
      setState(() => confirmPasswordError = "Confirm Password wajib diisi");
    } else if (confirmPasswordController.text != passwordController.text) {
      setState(() => confirmPasswordError = "Password dan konfirmasi password harus sama");
    }

    if (nameError != null || emailError != null || passwordError != null || confirmPasswordError != null) return;

    if (!agreeToTerms) {
      _showMessage("Harap setujui syarat & ketentuan");
      return;
    }

    setState(() => isLoading = true);

    final body = {
      "email": emailController.text.trim(),
      "password": passwordController.text,
      "name": nameController.text.trim(),
      "role": 2,
      "fromApp": true,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage("Registrasi berhasil!");

        // TODO: navigate to OTP page
        Navigator.pushNamed(
          context,
          "otp",
          arguments: {
            "email": emailController.text.trim(),
          },
        );
      } else {
        final error = jsonDecode(response.body);
        _showMessage("Gagal: ${error["message"] ?? response.body}");
      }
    } catch (e) {
      _showMessage("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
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
          "Daftar Akun",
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
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const Text(
                    "Silahkan isi detail informasi di bawah ini",
                    style: TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 20),

                  //* Full Name field
                  _buildTextField(
                    "Nama Lengkap",
                    Icons.person_2_outlined,
                    "Masukan nama lengkap",
                    nameController,
                    errorText: nameError,
                  ),

                  const SizedBox(height: 16),

                  //* Email field
                  _buildTextField(
                    "Alamat Email",
                    Icons.email_outlined,
                    "Masukan alamat email",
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
                    () => setState(() => obscureConfirmPassword = !obscureConfirmPassword),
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
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: isLoading ? null : register,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Daftar",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  //* Divider with text
                  // Row(
                  //   children: [
                  //     Expanded(child: Divider(color: Colors.white.withOpacity(0.7))),
                  //     const Padding(
                  //       padding: EdgeInsets.symmetric(horizontal: 8),
                  //       child: Text(
                  //         "Atau masuk dengan",
                  //         style: TextStyle(color: Colors.white, fontSize: 13),
                  //       ),
                  //     ),
                  //     Expanded(child: Divider(color: Colors.white.withOpacity(0.7))),
                  //   ],
                  // ),
                  // const SizedBox(height: 20),

                  // //* Google button
                  // SizedBox(
                  //   width: double.infinity,
                  //   child: OutlinedButton.icon(
                  //     style: OutlinedButton.styleFrom(
                  //       padding: const EdgeInsets.symmetric(vertical: 12),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(50),
                  //       ),
                  //       backgroundColor: Color(0xffdeefff),
                  //     ),
                  //     onPressed: () {},
                  //     icon: Image.asset("assets/icons_google.png", height: 22),
                  //     label: const Text(
                  //       "Google",
                  //       style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                  //     ),
                  //   ),
                  // ),

                  // const SizedBox(height: 30),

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
            hintText: "Masukan password",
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