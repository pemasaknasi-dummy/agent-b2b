// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/pages/affiliate_commision.dart';
import 'package:travel_buddies_apps/pages/affiliate_link_detail.dart';
import 'package:travel_buddies_apps/pages/affiliate_trip_assign.dart';
import 'package:travel_buddies_apps/widgets/travel_cards.dart';

class AffiliateHome extends StatefulWidget {
  const AffiliateHome({super.key});

  @override
  State<AffiliateHome> createState() => _AffiliateHomeState();
}

class _AffiliateHomeState extends State<AffiliateHome> with SingleTickerProviderStateMixin {
  bool _isRegistered = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> _affiliateLinks = [
    {
      'title': 'Open Trip Labuan Bajo 3D2N',
      'commission': 'Rp 187.000',
      'clicks': 30,
      'bought': 28,
    },
    {
      'title': 'Open Trip Labuan Bajo 3D2N',
      'commission': 'Rp 205.000',
      'clicks': 30,
      'bought': 28,
    },
    {
      'title': 'Open Trip Labuan Bajo 3D2N',
      'commission': 'Rp 87.000',
      'clicks': 30,
      'bought': 28,
    },
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      setState(() => _isRegistered = true);
      _fadeController.forward();
      _showSuccessModal();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _showSuccessModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //* Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              //* Banner image
              Center(
                child: Image.asset("assets/affiliate_regis_success.webp", height: 160),
              ),
              const SizedBox(height: 16),

              //* Title
              const Text(
                "Pendaftaran Berhasil!",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),

              //* Subtitle
              const Text(
                "Sekarang, setiap paket trip Travel Buddies yang kamu bagikan akan otomatis terdaftar sebagai link afiliasi. Siap mulai mengumpulkan komisi dan reward dari setiap paket yang kamu bagikan?",
                style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
              ),
              const SizedBox(height: 24),

              //* Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0096F3),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "Ok, Mengerti",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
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
          "Travel Buddies Affiliate",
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
      body: _isRegistered ? _buildRegisteredBody() : _buildProcessingBody(),
    );
  }

  //* Processing State
  Widget _buildProcessingBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  child: Image.asset(
                    "assets/affiliate_banner.webp",
                    height: 140,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Pendaftaran Sedang Diproses",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Terima kasih sudah mendaftar sebagai Affiliate Travel Buddies. Saat ini tim kami sedang memverifikasi akunmu. Setelah disetujui, kamu dapat mulai membagikan trip dan menggunakan fitur Affiliate Program.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, height: 1.6),
                ),
                const SizedBox(height: 20),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF1565C0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //* Registered State
  Widget _buildRegisteredBody() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Commission Banner
            _buildCommissionBanner(),
            const SizedBox(height: 16),

            // Global Performance
            _buildPerformaGlobal(),
            const SizedBox(height: 12),

            // Trip Assign
            _buildTripAssign(),
            const SizedBox(height: 25),

            // Affiliate Link Performance
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              child: const Text(
                "Performa Link Affiliasimu",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            ..._affiliateLinks.map(_buildAffiliateLinkCard),

            // Recommendations
            TravelCards(title: "Yang Bisa Kamu Rekomendasikan", filterSection: "recommended"),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCommissionBanner() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0XFF167CFB),
            Color(0XFF0061E3),
          ],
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
                  "Estimasi Komisi",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Rp 1.375.000",
                  style: TextStyle(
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
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Rp 650.000",
                          style: TextStyle(color: Colors.white, fontSize: 12),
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
                  MaterialPageRoute(builder: (_) => const AffiliateCommission()),
                ),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    "assets/icons/icon_withdrawal.webp", height: 25,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Tarik Dana",
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPerformaGlobal() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Performa Global",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildStatItem(
                    Image.asset(
                      "assets/icons/icon_cursor.webp",
                      width: 20,
                      height: 20,
                      fit: BoxFit.cover,
                    ),
                    "230", "Booking",
                    Color(0XFFEAF3FF)
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildStatItem(
                    Image.asset(
                      "assets/icons/icon_purchase.webp",
                      width: 20,
                      height: 20,
                      fit: BoxFit.cover,
                    ),
                    "84", "Pembelian",
                    Color(0XFFE7FFED)
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildStatItem(
                    Image.asset(
                      "assets/icons/icon_conversion.webp",
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                    "6.7%", "Konversi",
                    Color(0XFFFFF8EA)
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(Widget icon, String value, String label, Color bgColor) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: icon,
          ),
          const SizedBox(height: 6),
          Text(value,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildTripAssign() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AffiliateTripAssign()),
      ),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(
                "assets/icons/icon_trip_assign.webp",
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "4 Trip Assign",
              style: TextStyle(fontWeight: FontWeight.w500)
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.chevron_right, color: Color(0xFF1B75BC)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAffiliateLinkCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AffiliateLinkDetail()),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text("Estimasi Komisi",
                        style: const TextStyle(fontSize: 12, color: Colors.black87)),
                      const SizedBox(width: 5),
                      Text("${item['commission']}",
                        style: const TextStyle(fontSize: 12, color: Colors.black, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Image.asset(
                        "assets/icons/icon_cursor.webp",
                        width: 15,
                        height: 15,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${item['clicks']} Klik",
                        style: const TextStyle(fontSize: 12, color: Colors.black87)
                      ),
                      const SizedBox(width: 14),
                      Image.asset(
                        "assets/icons/icon_purchase.webp",
                        width: 15,
                        height: 15,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${item['bought']} Dibeli",
                        style: const TextStyle(fontSize: 12, color: Colors.black87)
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.chevron_right, color: Color(0xFF1B75BC)),
            ),
          ],
        ),
      ),
    );
  }
}