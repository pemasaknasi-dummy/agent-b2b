// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class Otp extends StatefulWidget {
  final String email;
  final String? registrationToken;
  final String? mode;

  const Otp({
    super.key,
    required this.email,
    this.registrationToken,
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
  String? registrationToken;

  @override
  void initState() {
    super.initState();
    registrationToken = widget.registrationToken;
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

    //* Validate OTP length
    if (code.length != 6) {
      _showMessage("Masukkan 6 digit OTP");
      return;
    }

    setState(() => isLoading = true);

    try {
      Map<String, dynamic> body;

      if (widget.mode == "forgot-password") {
        //* Prepare body for forgot-password mode
        body = {"email": widget.email, "otp": code, "mode": "forgot-password"};
      } else {
        //* Prepare body for registration mode
        body = {
          "email": widget.email,
          "registrationToken": registrationToken,
          "otp": code,
        };
      }

      //* Call verify-otp API
      final response = await ApiService.post("/auth/verify-otp", body: body);

      //* Parse response
      dynamic data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        _showMessage("Response tidak valid dari server");
        return;
      }

      //* Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage("OTP berhasil diverifikasi", success: true);

        if (widget.mode == "forgot-password") {
          //* Navigate to reset password page
          Navigator.pushNamed(
            context,
            "resetPassword",
            arguments: {"email": widget.email, "otp": code},
          );
        } else {
          //* Navigate to login after successful registration
          Navigator.pushNamedAndRemoveUntil(context, "login", (route) => false);
        }
      } else {
        //* Handle error responses
        String errorMessage = "OTP tidak valid";

        if (data is Map) {
          errorMessage = data["message"] ?? data["error"] ?? errorMessage;
        }

        _showMessage(errorMessage);

        //* Optionally clear OTP fields on error
        for (var controller in _controllers) {
          controller.clear();
        }

        //* Focus on first field
        if (_focusNodes.isNotEmpty) {
          FocusScope.of(context).requestFocus(_focusNodes[0]);
        }
      }
    } catch (e) {
      debugPrint("OTP verification error");
      _showMessage("Terjadi kesalahan");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> resendOtp() async {
    if (resendCountdown > 0) return;

    setState(() => isLoading = true);

    try {
      final body = {
        "email": widget.email,
        "mode": widget.mode == "forgot-password"
            ? "forgot-password"
            : "registration",
      };

      //* Attach registrationToken ONLY for registration mode
      if (widget.mode != "forgot-password") {
        if (registrationToken != null) {
          body["registrationToken"] = registrationToken!;
        }
      }

      final response = await ApiService.post("/auth/resend-otp", body: body);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data["registrationToken"] != null) {
          setState(() {
            registrationToken = data["registrationToken"].toString();
          });
        }

        _showMessage("OTP telah dikirim", success: true);
        startCountdown();
      } else {
        final data = jsonDecode(response.body);
        _showMessage(data["message"] ?? "Gagal mengirim OTP");
      }
    } catch (e) {
      debugPrint("OTP verification error");
      _showMessage("Terjadi kesalahan");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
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

  String formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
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
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        automaticallyImplyLeading: false,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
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
                            color: Colors.black.withValues(alpha: 0.1),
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
                                      FocusScope.of(
                                        context,
                                      ).requestFocus(_focusNodes[index + 1]);
                                    }
                                    if (value.isEmpty && index > 0) {
                                      FocusScope.of(
                                        context,
                                      ).requestFocus(_focusNodes[index - 1]);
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
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: isLoading ? null : verifyOtp,
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      "Verifikasi",
                                      style: TextStyle(color: Colors.white),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          //* Resend text
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: (resendCountdown == 0 && !isLoading)
                                    ? resendOtp
                                    : null,
                                child: resendCountdown == 0
                                    ? const Text(
                                        "Kirim Ulang",
                                        style: TextStyle(color: Colors.blue),
                                      )
                                    : RichText(
                                        text: TextSpan(
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.black,
                                          ),
                                          children: [
                                            const TextSpan(
                                              text:
                                                  "Tidak menerima kode? Kirim ulang ",
                                            ),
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
