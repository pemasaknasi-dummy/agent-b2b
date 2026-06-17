// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/pages/affiliate_home.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class AffiliateRegistration extends StatefulWidget {
  const AffiliateRegistration({super.key});

  @override
  State<AffiliateRegistration> createState() => _AffiliateRegistrationState();
}

class _AffiliateRegistrationState extends State<AffiliateRegistration> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _linkSocialMediaController =
      TextEditingController();
  final TextEditingController _domicileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _followerController = TextEditingController();
  final TextEditingController _avgViewController = TextEditingController();
  final TextEditingController _avgEngagementController =
      TextEditingController();
  final TextEditingController _referralCodeController = TextEditingController();

  String? _selectedSocialMedia;
  String? _selectedNiche;

  bool _agreedToTerms = false;
  bool _isLoading = false;

  Timer? _debounceTimer;
  Completer<Iterable<String>>? _debounceCompleter;

  bool _isValidPhone(String phone) {
    return RegExp(r'^\d{10,13}$').hasMatch(phone);
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );

    return emailRegex.hasMatch(email);
  }

  final List<String> _socialMediaOptions = [
    "Instagram",
    "TikTok",
    "YouTube",
    "Facebook",
    "X (Twitter)",
  ];

  final List<String> _nicheOptions = [
    "Travel",
    "Foods",
    "Sport",
    "Style / Fashion",
    "Beauty",
    "Automotive",
    "Lifestyle",
    "Others",
  ];

  bool get _isFormValid =>
      _nameController.text.isNotEmpty &&
      _domicileController.text.isNotEmpty &&
      _usernameController.text.isNotEmpty &&
      _linkSocialMediaController.text.isNotEmpty &&
      _isValidEmail(_emailController.text) &&
      _isValidPhone(_phoneController.text) &&
      _followerController.text.isNotEmpty &&
      _avgEngagementController.text.isNotEmpty &&
      _avgViewController.text.isNotEmpty &&
      _selectedSocialMedia != null &&
      _selectedNiche != null &&
      _agreedToTerms;

  @override
  void initState() {
    super.initState();
    AnalyticsService.logViewAffiliateRegistration();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _domicileController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _followerController.dispose();
    super.dispose();
  }

  void _showCheckReferralModal() {
    final code = _referralCodeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan masukkan kode referral terlebih dahulu"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    //* If code contains lowercase, skip API and show invalid directly
    final isLowercase = code != code.toUpperCase();
    final verificationFuture = isLowercase
        ? Future.value(<String, dynamic>{
            'statusCode': 400,
            'message': 'Pastikan kode referral yang Anda masukkan sudah benar.',
          })
        : ApiService.verifyReferralCode(code);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return FutureBuilder<Map<String, dynamic>>(
          future: verificationFuture,
          builder: (context, snapshot) {
            final isLoading =
                snapshot.connectionState == ConnectionState.waiting;
            bool isValid = false;
            String message =
                "Pastikan kode referral yang Anda masukkan sudah benar.";

            if (!isLoading && snapshot.hasData) {
              final response = snapshot.data!;
              isValid =
                  response['statusCode'] == 200 ||
                  response['statusCode'] == 201;
              if (response['message'] != null) {
                message = response['message'];
              } else if (isValid) {
                message = "Kode referral '$code' dapat digunakan.";
              }
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoading) ...[
                      const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF0084FF),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Mengecek kode referral...",
                        style: TextStyle(fontSize: 15, color: Colors.black87),
                      ),
                    ] else ...[
                      Icon(
                        isValid ? Icons.check_circle : Icons.error,
                        color: isValid ? Colors.green : Colors.red,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isValid
                            ? "Kode Referral Valid!"
                            : "Kode Referral Tidak Ditemukan",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0084FF),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Tutup",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitRegistration() async {
    if (!_isFormValid) return;

    setState(() => _isLoading = true);

    try {
      final response = await ApiService.post(
        "/affiliate/applications",
        body: {
          "fullName": _nameController.text.trim(),
          "domicile": _domicileController.text.trim(),
          "email": _emailController.text.trim(),
          "phone": _phoneController.text.trim(),
          "socialMediaAccount": _usernameController.text.trim(),
          "platform": _selectedSocialMedia,
          "usernameLink": _linkSocialMediaController.text.trim(),
          "followersCount": int.parse(_followerController.text.trim()),
          "niche": _selectedNiche,
          "rangeViews": int.parse(_avgViewController.text.trim()),
          "rangeEngagement": _avgEngagementController.text.trim(),
          "referredByCode": _referralCodeController.text.trim(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        //* Save local flag so profile page knows user has applied
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool("affiliate_applied", true);

        _showMessage("Pendaftaran berhasil!", success: true);
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const AffiliateHome(isApproved: false),
            ),
          );
          if (mounted) setState(() => _isLoading = false);
        });
      } else {
        final data = json.decode(response.body);
        _showMessage(data["message"] ?? "Gagal mendaftar");
      }
    } catch (e) {
      _showMessage("Terjadi kesalahan. Silahkan coba lagi");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message, {bool success = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: success ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Daftar Afiliate Program",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade300, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //* Page title + description
              const Text(
                "Bergabung Menjadi\nAffiliate Travel Buddies",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Yuk isi form di bawah ini untuk bergabung sebagai Affiliate Travel Buddies.\nSetelah disetujui, kamu akan mendapatkan link referral khusus yang bisa kamu bagikan ke teman, komunitas, atau audiens kamu.",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),

              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //* Informasi Dasar
                    const Text(
                      "Informasi Dasar",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),

                    //* Fullname
                    _buildFieldLabel("Nama Lengkap", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _nameController,
                      hint: "Masukkan Nama Lengkap",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),

                    //* Domicile
                    _buildFieldLabel("Domisili", required: true),
                    const SizedBox(height: 6),
                    _buildLocationAutocomplete(),
                    const SizedBox(height: 18),

                    //* Email
                    _buildFieldLabel("Alamat Email", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _emailController,
                      hint: "Masukkan Alamat Email",
                      keyboardType: TextInputType.emailAddress,
                      isEmail: true,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Gunakan alamat email sesuai di aplikasi jika kamu sudah terdaftar di aplikasi Travel Buddies",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),

                    //* Phone
                    _buildFieldLabel(
                      "Nomor HP (WhatsApp Aktif)",
                      required: true,
                    ),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _phoneController,
                      hint: "Masukkan Nomor WhatsApp",
                      keyboardType: TextInputType.phone,
                      isPhone: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(13),
                      ],
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 22),

                    //* Social Media
                    const Text(
                      "Akun Media Sosial",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),

                    //* Social media type
                    _buildFieldLabel("Tipe Sosial Media", required: true),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      hint: "Pilih Salah Satu",
                      value: _selectedSocialMedia,
                      items: _socialMediaOptions,
                      onChanged: (val) =>
                          setState(() => _selectedSocialMedia = val),
                    ),
                    const SizedBox(height: 18),

                    //* Link/URL Social Media
                    _buildFieldLabel("Link/URL Social Media", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _linkSocialMediaController,
                      hint: "Masukkan Link/URL Social Media",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),

                    //* Username
                    _buildFieldLabel("Username", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _usernameController,
                      hint: "Masukkan Username Social Media",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),

                    //* Followers Count
                    _buildFieldLabel("Jumlah Followers", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _followerController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      hint: "Masukkan Jumlah Followers",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),

                    //* Niche
                    _buildFieldLabel("Niche", required: true),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      hint: "Pilih Salah Satu",
                      value: _selectedNiche,
                      items: _nicheOptions,
                      onChanged: (val) => setState(() => _selectedNiche = val),
                    ),
                    const SizedBox(height: 18),

                    //* Average views
                    _buildFieldLabel("Rata - Rata Views", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _avgViewController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      hint: "Masukkan Rata-Rata Views",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),

                    //* Average engagement
                    _buildFieldLabel("Rata - Rata Engagement", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _avgEngagementController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      hint: "Masukkan Rata-Rata Engagement",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),

                    //* Referral code
                    _buildFieldLabel(
                      "Masukan kode referral (Opsional)",
                      required: false,
                    ),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _referralCodeController,
                      hint: "Masukan kode referral disini",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          _showCheckReferralModal();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(
                            color: Color(0xFF0084FF),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "Cek Kode",
                          style: TextStyle(
                            color: Color(0xFF0084FF),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    //* Terms checkbox
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _agreedToTerms,
                            onChanged: (val) =>
                                setState(() => _agreedToTerms = val ?? false),
                            activeColor: const Color(0xFF1A6FD4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            side: BorderSide(color: Colors.grey.shade400),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(
                              () => _agreedToTerms = !_agreedToTerms,
                            ),
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade800,
                                  height: 1.5,
                                ),
                                children: const [
                                  TextSpan(
                                    text:
                                        "Saya setuju dengan Syarat dan Ketentuan dan Kebijakan Privasi",
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    //* Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: _isFormValid ? _submitRegistration : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0096F3),
                          disabledBackgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Daftar",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              //* Footer
              Center(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    children: const [
                      TextSpan(text: "Made by "),
                      TextSpan(
                        text: "travelbuddies",
                        style: TextStyle(
                          color: Color(0xFF25A6DD),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextSpan(text: " team"),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //* Helpers
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: child,
    );
  }

  Widget _buildFieldLabel(String label, {bool required = false}) {
    final hasOptional = label.endsWith("(Opsional)");
    final mainLabel = hasOptional ? label.replaceAll(" (Opsional)", "") : label;

    return Row(
      children: [
        Text(
          mainLabel,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        if (required) ...[
          const Text("*", style: TextStyle(color: Colors.red, fontSize: 14)),
        ],
        if (hasOptional) ...[
          const Text(
            " (Opsional)",
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Colors.black87,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    void Function(String)? onChanged,
    bool isEmail = false,
    bool isPhone = false,
  }) {
    final isInvalidEmail =
        isEmail &&
        controller.text.isNotEmpty &&
        !RegExp(
          r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
        ).hasMatch(controller.text);
    final isInvalidPhone =
        isPhone &&
        controller.text.isNotEmpty &&
        !RegExp(r'^\d{10,13}$').hasMatch(controller.text);

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1A6FD4)),
        ),
        errorText: isInvalidEmail
            ? "Format email tidak valid"
            : isInvalidPhone
            ? "Nomor handphone harus 10-13 digit"
            : null,
      ),
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: const TextStyle(fontSize: 14, color: Colors.black87),
      hint: Text(
        hint,
        style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1A6FD4)),
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(item, style: const TextStyle(fontSize: 14)),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  Future<List<String>> _searchLocations(String query) async {
    if (query.isEmpty) return [];
    try {
      final response = await ApiService.get("/locations?q=$query");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List items = [];
        if (data is List) {
          items = data;
        } else if (data is Map) {
          if (data['data'] is List) {
            items = data['data'];
          } else if (data['items'] is List) {
            items = data['items'];
          }
        }

        return items
            .map<String>((e) {
              if (e is String) return e;
              if (e is Map) {
                return (e['name'] ??
                        e['locationName'] ??
                        e['city'] ??
                        e['label'] ??
                        '')
                    .toString();
              }
              return '';
            })
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (e) {
      debugPrint("Error fetching locations: $e");
    }
    return [];
  }

  Future<Iterable<String>> _debouncedSearch(String query) {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
      if (_debounceCompleter != null && !_debounceCompleter!.isCompleted) {
        _debounceCompleter!.complete(const Iterable<String>.empty());
      }
    }

    _debounceCompleter = Completer<Iterable<String>>();

    _debounceTimer = Timer(const Duration(milliseconds: 800), () async {
      final results = await _searchLocations(query);
      if (_debounceCompleter != null && !_debounceCompleter!.isCompleted) {
        _debounceCompleter!.complete(results);
      }
    });

    return _debounceCompleter!.future;
  }

  Widget _buildLocationAutocomplete() {
    return LayoutBuilder(
      builder: (context, constraints) => Autocomplete<String>(
        optionsBuilder: (TextEditingValue textEditingValue) async {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<String>.empty();
          }
          return await _debouncedSearch(textEditingValue.text);
        },
        onSelected: (String selection) {
          setState(() {
            _domicileController.text = selection;
          });
        },
        fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: (val) {
              setState(() {
                _domicileController.text = val;
              });
            },
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: "Cari Domisili (misal: Jakarta)",
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF1A6FD4)),
              ),
            ),
          );
        },
        optionsViewBuilder: (context, onSelected, options) {
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: 250,
                  maxWidth: constraints.maxWidth,
                ),
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (context, index) =>
                      Divider(height: 1, color: Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    final option = options.elementAt(index);
                    return InkWell(
                      onTap: () => onSelected(option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 14.0,
                        ),
                        child: Text(
                          option,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
