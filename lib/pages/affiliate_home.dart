// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/affiliate_commision.dart';
import 'package:travel_buddies_apps/pages/affiliate_link_detail.dart';
import 'package:travel_buddies_apps/pages/affiliate_link_list.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';
import 'package:travel_buddies_apps/widgets/travel_cards.dart';

class AffiliateHome extends StatefulWidget {
  final bool isApproved;
  const AffiliateHome({super.key, this.isApproved = false});

  @override
  State<AffiliateHome> createState() => _AffiliateHomeState();
}

class _AffiliateHomeState extends State<AffiliateHome>
    with SingleTickerProviderStateMixin {
  bool _isRegistered = false;
  bool _isLoading = true;
  bool _isLoadingCommission = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  //* Dashboard data from API
  Map<String, dynamic> _commission = {};
  Map<String, dynamic> _globalPerformance = {};
  List<dynamic> _linkPerformance = [];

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

    if (widget.isApproved) {
      _isRegistered = true;
      _fetchDashboard();
      _checkAndShowSuccessModal();
    } else {
      _isLoading = false;
    }
    AnalyticsService.logViewAffiliate();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _fetchDashboard() async {
    try {
      final response = await ApiService.get("/affiliate/dashboard");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (mounted) {
          setState(() {
            _commission = data["commission"] ?? {};
            _globalPerformance = data["globalPerformance"] ?? {};
            _linkPerformance = data["linkPerformance"] ?? [];
            _isLoading = false;
            _isLoadingCommission = false;
          });
          _fadeController.forward();
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _isLoadingCommission = false;
          });
          _fadeController.forward();
        }
      }
    } catch (e) {
      debugPrint("Error fetching affiliate dashboard: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingCommission = false;
        });
        _fadeController.forward();
      }
    }
  }

  Future<void> _checkAndShowSuccessModal() async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyShown =
        prefs.getBool("affiliate_success_modal_shown") ?? false;
    if (alreadyShown || !mounted) return;

    //* Mark as shown so it won't appear again
    await prefs.setBool("affiliate_success_modal_shown", true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showSuccessModal();
    });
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
                child: Image.asset(
                  "assets/affiliate_regis_success.webp",
                  height: 160,
                ),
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
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.black87,
                ),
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
      backgroundColor: Colors.grey.shade100,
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
      body: _isRegistered
          ? (_isLoading ? _buildLoadingBody() : _buildRegisteredBody())
          : _buildProcessingBody(),
    );
  }

  //* Loading State
  Widget _buildLoadingBody() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
      ),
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
            //* Commission Banner
            _buildCommissionBanner(),
            const SizedBox(height: 16),

            //* Global Performance
            _buildPerformaGlobal(),
            const SizedBox(height: 20),

            // Trip Assign
            // _buildTripAssign(),
            // const SizedBox(height: 25),

            //* Affiliate Link Performance
            if (_linkPerformance.isNotEmpty) ...[
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                child: const Text(
                  "Performa Link Afiliasimu",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),

              //* Sort by bought/purchases descending, limit to 3
              ...(List<dynamic>.from(_linkPerformance)..sort((a, b) {
                    final boughtA = (a['bought'] ?? a['purchases'] ?? 0) as num;
                    final boughtB = (b['bought'] ?? b['purchases'] ?? 0) as num;
                    return boughtB.compareTo(boughtA);
                  }))
                  .take(3)
                  .map(_buildAffiliateLinkCard),

              //* "Lihat Semua" button
              if (_linkPerformance.length > 3)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AffiliateLinkList(
                                linkPerformance: _linkPerformance,
                              ),
                            ),
                          ).then((_) {
                            if (mounted) {
                              setState(() => _isLoadingCommission = true);
                              _fetchDashboard();
                            }
                          }),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0088FF),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Lihat Semua",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],

            //* Recommendations
            TravelCards(
              title: "Yang Bisa Kamu Rekomendasikan",
              filterSection: "recommended",
              isAffiliate: true,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCommissionBanner() {
    final total = _commission["availableBalance"] ?? 0;
    final pending = _commission["pendingRevenue"] ?? 0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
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
                onTap: () =>
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AffiliateCommission(),
                      ),
                    ).then((_) {
                      if (mounted) {
                        setState(() => _isLoadingCommission = true);
                        _fetchDashboard();
                      }
                    }),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    "assets/icons/icon_withdrawal.webp",
                    height: 25,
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
    final bookings = _globalPerformance["bookings"] ?? 0;
    final purchases = _globalPerformance["purchases"] ?? 0;
    final conversionRate = _globalPerformance["conversionRate"] ?? 0;
    final conversionStr = conversionRate is double
        ? "${conversionRate.toStringAsFixed(1)}%"
        : "$conversionRate%";

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Performa Global",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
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
                      "$bookings",
                      "Booking",
                      Color(0XFFEAF3FF),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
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
                      "$purchases",
                      "Pembelian",
                      Color(0XFFE7FFED),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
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
                      conversionStr,
                      "Konversi",
                      Color(0XFFFFF8EA),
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

  Widget _buildStatItem(
    Widget icon,
    String value,
    String label,
    Color bgColor,
  ) {
    return Column(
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
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  // Widget _buildTripAssign() {
  //   return GestureDetector(
  //     onTap: () => Navigator.push(
  //       context,
  //       MaterialPageRoute(builder: (_) => const AffiliateTripAssign()),
  //     ),
  //     child: Container(
  //       margin: EdgeInsets.symmetric(horizontal: 16),
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.circular(12),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.black.withOpacity(0.15),
  //             blurRadius: 4,
  //             offset: const Offset(0, 2),
  //           ),
  //         ],
  //       ),
  //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  //       child: Row(
  //         children: [
  //           Container(
  //             padding: const EdgeInsets.all(8),
  //             decoration: BoxDecoration(
  //               color: Colors.blue.shade50,
  //               borderRadius: BorderRadius.circular(8),
  //             ),
  //             child: Image.asset(
  //               "assets/icons/icon_trip_assign.webp",
  //               width: 20,
  //               height: 20,
  //               fit: BoxFit.contain,
  //             ),
  //           ),
  //           const SizedBox(width: 10),
  //           const Text(
  //             "4 Trip Assign",
  //             style: TextStyle(fontWeight: FontWeight.w500),
  //           ),
  //           const Spacer(),
  //           Container(
  //             padding: const EdgeInsets.all(3),
  //             decoration: BoxDecoration(
  //               color: Colors.blue.shade50,
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //             child: const Icon(Icons.chevron_right, color: Color(0xFF1B75BC)),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildAffiliateLinkCard(dynamic item) {
    final title = item['tripTitle'] ?? '-';
    final estimatedCommission = item['estimatedCommission'] ?? 0;
    final clicks = item['clicks'] ?? 0;
    final bought = item['bought'] ?? item['purchases'] ?? 0;

    return GestureDetector(
      onTap: () =>
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AffiliateLinkDetail(linkData: item),
            ),
          ).then((_) {
            if (mounted) {
              setState(() => _isLoadingCommission = true);
              _fetchDashboard();
            }
          }),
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
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        "Komisi Kamu",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        Formatter.formatPriceWithDecimal(estimatedCommission),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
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
                        "$clicks Klik",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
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
                        "$bought Dibeli",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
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
