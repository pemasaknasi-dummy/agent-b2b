import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_buddies_apps/pages/affiliate_home.dart';

class AffiliateRegistration extends StatefulWidget {
  const AffiliateRegistration({super.key});

  @override
  State<AffiliateRegistration> createState() => _AffiliateRegistrationState();
}

class _AffiliateRegistrationState extends State<AffiliateRegistration> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _followerController = TextEditingController();

  String? _selectedSocialMedia;
  String? _selectedFollowers;
  String? _selectedNiche;
  String? _selectedAvgViews;
  String? _selectedAvgEngagement;
  bool _agreedToTerms = false;
  bool _isLoading = false;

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
    "Twitter / X",
    "Blog / Website",
    "Lainnya",
  ];

  final List<String> _followerOptions = [
    "< 1.000",
    "1.000 – 10.000",
    "10.000 – 50.000",
    "50.000 – 100.000",
    "> 100.000",
  ];

  final List<String> _nicheOptions = [
    "< 1.000",
    "1.000 – 10.000",
    "10.000 – 50.000",
    "50.000 – 100.000",
    "> 100.000",
  ];

  final List<String> _avgViewOptions = [
    "< 1.000",
    "1.000 – 10.000",
    "10.000 – 50.000",
    "50.000 – 100.000",
    "> 100.000",
  ];

  final List<String> _avgEngagementOptions = [
    "< 1.000",
    "1.000 – 10.000",
    "10.000 – 50.000",
    "50.000 – 100.000",
    "> 100.000",
  ];

  bool get _isFormValid =>
      _nameController.text.isNotEmpty &&
      _isValidEmail(_emailController.text) &&
      _isValidPhone(_phoneController.text) &&
      _selectedSocialMedia != null &&
      _selectedFollowers != null &&
      _selectedNiche != null &&
      _selectedAvgViews != null &&
      _selectedAvgEngagement != null &&
      _agreedToTerms;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _followerController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_isFormValid) return;

    setState(() => _isLoading = true);
    
    // TODO: wire up API call
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AffiliateHome(),
        ),
      );
      if (mounted) setState(() => _isLoading = false);
    });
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

                    //* Name
                    _buildFieldLabel("Nama Lengkap"),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _nameController,
                      hint: "John Doe",
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),

                    //* Email
                    _buildFieldLabel("Alamat Email", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _emailController,
                      hint: "johndoe@gmail.com",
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
                    _buildFieldLabel("Nomor HP (WhatsApp Aktif)", required: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _phoneController,
                      hint: "Masukkan nomor whatsapp",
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
                      hint: "Pilih salah satu",
                      value: _selectedSocialMedia,
                      items: _socialMediaOptions,
                      onChanged: (val) =>
                          setState(() => _selectedSocialMedia = val),
                    ),
                    const SizedBox(height: 18),

                    //* Followers count
                    _buildFieldLabel("Jumlah Followers", required: true),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      hint: "Pilih salah satu",
                      value: _selectedFollowers,
                      items: _followerOptions,
                      onChanged: (val) =>
                          setState(() => _selectedFollowers = val),
                    ),
                    const SizedBox(height: 18),

                    //* Niche
                    _buildFieldLabel("Niche", required: true),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      hint: "Pilih salah satu",
                      value: _selectedNiche,
                      items: _nicheOptions,
                      onChanged: (val) =>
                          setState(() => _selectedNiche = val),
                    ),
                    const SizedBox(height: 18),

                    //* Average views
                    _buildFieldLabel("Rata - Rata Views", required: true),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      hint: "Pilih salah satu",
                      value: _selectedAvgViews,
                      items: _avgViewOptions,
                      onChanged: (val) =>
                          setState(() => _selectedAvgViews = val),
                    ),
                    const SizedBox(height: 18),

                    //* Average engagement
                    _buildFieldLabel("Rata - Rata Engagement", required: true),
                    const SizedBox(height: 6),
                    _buildDropdown(
                      hint: "Pilih salah satu",
                      value: _selectedAvgEngagement,
                      items: _avgEngagementOptions,
                      onChanged: (val) =>
                          setState(() => _selectedAvgEngagement = val),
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
                            onTap: () =>
                                setState(() => _agreedToTerms = !_agreedToTerms),
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade800,
                                  height: 1.5,
                                ),
                                children: const [
                                  TextSpan(text: "Saya setuju dengan Syarat dan Ketentuan dan Kebijakan Privasi"),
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
                        onPressed: _isFormValid ? _onSubmit : null,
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
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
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

  //  Helpers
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
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (required) ...[
          const SizedBox(width: 3),
          const Text(
            "*",
            style: TextStyle(color: Colors.red, fontSize: 14),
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
    final isInvalidEmail = isEmail && controller.text.isNotEmpty &&
        !RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(controller.text);
    final isInvalidPhone = isPhone && controller.text.isNotEmpty &&
        !RegExp(r'^\d{10,13}$').hasMatch(controller.text);

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey.shade400,
          fontSize: 14,
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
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
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF1A6FD4)),
        ),
      ),
      items: items
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item, style: const TextStyle(fontSize: 14)),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}