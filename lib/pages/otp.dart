import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class Otp extends StatefulWidget {
  final String email;
  final String? mode;

  const Otp({
    super.key,
    required this.email,
    required this.mode,
  });

  @override
  State<Otp> createState() => _OtpState();
}

class _OtpState extends State<Otp> {
  bool isLoading = false;
  bool isButtonEnabled = false;
  int resendCountdown = 60;
  Timer? countdownTimer;

  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  String formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(6, (_) => TextEditingController());
    _focusNodes = List.generate(6, (_) => FocusNode());

    startCountdown();

    for (var controller in _controllers) {
      controller.addListener(() {
        final code = _controllers.map((c) => c.text).join();
        setState(() => isButtonEnabled = code.length == 6);
      });
    }
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void startCountdown() {
    resendCountdown = 60;
    countdownTimer?.cancel();

    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown == 0) {
        timer.cancel();
      } else {
        setState(() => resendCountdown--);
      }
    });
  }

  Future<void> verifyOtp() async {
    final code = _controllers.map((c) => c.text).join();

    if (code.length != 6) return;

    //* For forgot-password, skip verify-otp API call
    //* OTP will be verified when calling /auth/reset-password
    if (widget.mode == "forgot-password") {
      Navigator.pushNamed(
        context,
        "resetPassword",
        arguments: {
          "email": widget.email,
          "otp": code,
        },
      );
      return;
    }

    //* For registration, call verify-otp API
    setState(() => isLoading = true);

    try {
      final body = {
        "email": widget.email,
        "otp": code,
      };

      final response = await ApiService.post(
        "/auth/verify-otp",
        body: body,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP berhasil diverifikasi")),
        );

        Navigator.pushNamedAndRemoveUntil(context, "login", (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data["message"] ??
              data["error"] ??
              "OTP tidak valid",
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> resendOtp() async {
    if (resendCountdown > 0) return;

    setState(() => isLoading = true);

    try {
      final body = {
        "email": widget.email,
      };

      //* Only add mode for forgot password
      if (widget.mode == "forgot-password") {
        body["mode"] = "forgot-password";
      }

      final response = await ApiService.post(
        "/auth/resend-otp",
        body: body,
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP baru dikirim")),
        );
        startCountdown();
      } else {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Gagal mengirim OTP")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0XFF25A6DD),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Kode OTP",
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
              onPressed: () => Navigator.pushNamed(context, "register"),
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

        //* Content
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 10,
                            color: Colors.black.withOpacity(0.1),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Masukkan Kode OTP",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Kami telah mengirim kode 6 digit ke email yang dipakai untuk registrasi",
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),

                          //* OTP Input fields
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(6, (index) {
                              return SizedBox(
                                width: 45,
                                child: TextField(
                                  controller: _controllers[index],
                                  focusNode: _focusNodes[index],
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  maxLength: 1,
                                  decoration: InputDecoration(
                                    counterText: "",
                                    filled: true,
                                    fillColor: Colors.grey.shade100,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    if (value.isNotEmpty && index < 5) {
                                      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
                                    }
                                    if (value.isEmpty && index > 0) {
                                      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
                                    }
                                  },
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 24),

                          //* Verify button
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
                              onPressed: verifyOtp,
                              child: isLoading
                                  ? const CircularProgressIndicator()
                                  : const Text("Verifikasi", style: TextStyle(color: Colors.white)),
                            ),
                          ),
                          const SizedBox(height: 16),

                          //* Resend text
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: (resendCountdown == 0 && !isLoading) ? resendOtp : null,
                                child: resendCountdown == 0
                                    ? const Text("Kirim Ulang", style: TextStyle(color: Colors.blue))
                                    : RichText(
                                        text: TextSpan(
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black,
                                          ),
                                          children: [
                                            const TextSpan(text: "Tidak menerima kode? Kirim ulang "),
                                            TextSpan(
                                              text: formatTime(resendCountdown),
                                              style: const TextStyle(
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
