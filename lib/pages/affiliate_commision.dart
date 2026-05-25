import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/affiliate_commision_history.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class AffiliateCommission extends StatefulWidget {
  const AffiliateCommission({super.key});

  @override
  State<AffiliateCommission> createState() => _AffiliateCommissionPageState();
}

class _AffiliateCommissionPageState extends State<AffiliateCommission> {
  final _formKey = GlobalKey<FormState>();
  final _accountNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _amountController = TextEditingController();

  bool _isLoadingCommission = true;
  bool _isSubmitting = false;
  dynamic total = 0;
  dynamic pending = 0;

  @override
  void initState() {
    super.initState();
    _fetchCommission();
    AnalyticsService.logViewAffiliateCommission();
  }

  Future<void> _fetchCommission() async {
    try {
      final response = await ApiService.get("/affiliate/dashboard");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final commission = data["commission"] ?? {};
        if (mounted) {
          setState(() {
            total = commission["availableBalance"] ?? 0;
            pending = commission["pendingRevenue"] ?? 0;
            _isLoadingCommission = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingCommission = false);
      }
    } catch (e) {
      debugPrint("Error fetching commission: $e");
      if (mounted) setState(() => _isLoadingCommission = false);
    }
  }

  @override
  void dispose() {
    _accountNameController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onTarikKomisi() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final amount = int.tryParse(
        _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
      );

      if (amount == null || amount <= 0) {
        _showMessage("Nominal komisi tidak valid");
        setState(() => _isSubmitting = false);
        return;
      }

      final response = await ApiService.post(
        "/affiliate/withdrawals",
        body: {
          "accountName": _accountNameController.text.trim(),
          "bankName": _bankNameController.text.trim(),
          "accountNumber": _accountNumberController.text.trim(),
          "amount": amount,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _accountNameController.clear();
        _bankNameController.clear();
        _accountNumberController.clear();
        _amountController.clear();
        _fetchCommission();
        if (mounted) _showSuccessDialog();
      } else {
        final data = json.decode(response.body);
        final message = data['message'] ?? 'Gagal mengajukan penarikan komisi';
        _showMessage(message);
      }
    } catch (e) {
      debugPrint("Error submitting withdrawal: $e");
      _showMessage("Terjadi kesalahan jaringan");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Color(0xFF0096F3),
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              "Pengajuan Berhasil!",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              "Penarikan komisi kamu sedang diproses. Estimasi waktu 5–7 hari kerja.",
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AffiliateCommissionHistory(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0096F3),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Ok, Mengerti",
                  style: TextStyle(fontSize: 15, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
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
          "Komisi",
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
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //* Commission Banner
              _buildCommissionBanner(),
              const SizedBox(height: 16),

              //* Form Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Informasi Penarikan Komisi",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildFieldLabel("Nama Akun Rekening"),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _accountNameController,
                      hint: "Masukkan Nama Akun Rekening",
                      validator: (v) => (v == null || v.isEmpty)
                          ? "Nama akun rekening wajib diisi"
                          : null,
                    ),
                    const SizedBox(height: 16),

                    _buildFieldLabel("Nama Bank"),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _bankNameController,
                      hint: "Masukkan Nama Bank",
                      validator: (v) => (v == null || v.isEmpty)
                          ? "Nama bank wajib diisi"
                          : null,
                    ),
                    const SizedBox(height: 16),

                    _buildFieldLabel("Nomor Rekening"),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _accountNumberController,
                      hint: "Masukkan Nomor Rekening",
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.isEmpty)
                          ? "Nomor rekening wajib diisi"
                          : null,
                    ),
                    const SizedBox(height: 16),

                    _buildFieldLabel("Nominal Komisi Yang Ingin Ditarik"),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _amountController,
                      hint: "Masukkan Nominal Komisi",
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.isEmpty)
                          ? "Nominal komisi wajib diisi"
                          : null,
                    ),
                    const SizedBox(height: 20),

                    //* Info Notice
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.yellow.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            color: Color(0xFF998000),
                            size: 25,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Penarikan komisi akan diproses dalam waktu 5–7 hari kerja setelah pengajuan dilakukan",
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF998000),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    //* Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _onTarikKomisi,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0096F3),
                          disabledBackgroundColor: const Color(
                            0xFF0096F3,
                          ).withOpacity(0.5),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                "Tarik Komisi",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //* Commission Banner
  Widget _buildCommissionBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0XFF167CFB), Color(0XFF0061E3)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Komisi Kamu",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                _isLoadingCommission
                    ? const SizedBox(
                        height: 28,
                        width: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        Formatter.formatPriceWithDecimal(total),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      const Text(
                        "Pending",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: _isLoadingCommission
                            ? const SizedBox(
                                height: 14,
                                width: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                Formatter.formatPriceWithDecimal(pending),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AffiliateCommissionHistory(),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: Color.fromRGBO(27, 117, 188, 1),
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Riwayat",
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  //* Label Field
  Widget _buildFieldLabel(String label) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        children: [
          TextSpan(text: label),
          const TextSpan(
            text: "*",
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }

  //* TextField
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color.fromRGBO(27, 117, 188, 1),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }
}
