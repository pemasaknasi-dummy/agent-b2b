import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class AffiliateLinkDetail extends StatefulWidget {
  final dynamic linkData;

  const AffiliateLinkDetail({super.key, required this.linkData});

  @override
  State<AffiliateLinkDetail> createState() => _AffiliateLinkDetailState();
}

class _AffiliateLinkDetailState extends State<AffiliateLinkDetail>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _isLoading = true;
  bool _isRenewing = false;
  Map<String, dynamic> _detailData = {};
  List<dynamic> _bookings = [];
  List<dynamic> _matchingBookings = [];
  List<dynamic> _nonMatchingBookings = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchLinkDetail();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  //* Build affiliate link URL based on environment
  String _buildAffiliateLink(String tripSlug, String slug) {
    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    final isProduction = !baseUrl.contains('banana');
    final domain = isProduction
        ? 'https://tb.travelbuddies.co.id'
        : 'https://banana-tb.travelbuddies.co.id';
    return '$domain/trip/$tripSlug?r=$slug';
  }

  //* Fetch link detail from API
  Future<void> _fetchLinkDetail() async {
    try {
      final tripId = widget.linkData['tripId'] ?? 1;

      if (tripId == null) {
        debugPrint("No linkId found in linkData");
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final response = await ApiService.get("/affiliate/links/$tripId");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _detailData = data;
            _bookings = data['bookings'] ?? [];
            final linkTripId = data['tripId']?.toString();
            _matchingBookings = _bookings
                .where((b) => b['tripId']?.toString() == linkTripId)
                .toList();
            _nonMatchingBookings = _bookings
                .where((b) => b['tripId']?.toString() != linkTripId)
                .toList();

            debugPrint("Link Trip ID: $linkTripId");
            debugPrint("Total Bookings: ${_bookings.length}");
            debugPrint("Matching: ${_matchingBookings.length}");
            debugPrint("Non-Matching: ${_nonMatchingBookings.length}");

            _isLoading = false;
          });
        }
      } else {
        debugPrint("Failed to fetch link detail: ${response.statusCode}");
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching link detail: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  //* Renew affiliate link via API
  Future<void> _renewLink() async {
    final linkId = _detailData['latestLinkId'];
    if (linkId == null) {
      _showMessage("Link ID tidak ditemukan");
      return;
    }

    setState(() => _isRenewing = true);

    try {
      final response = await ApiService.post("/affiliate/links/$linkId/renew");

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage("Link berhasil diperbarui!", success: true);
        await _fetchLinkDetail();
      } else {
        final data = jsonDecode(response.body);
        final message = data['message'] ?? 'Gagal memperbarui link';
        _showMessage(message);
      }
    } catch (e) {
      debugPrint("Error renewing link: $e");
      _showMessage("Terjadi kesalahan jaringan");
    } finally {
      if (mounted) setState(() => _isRenewing = false);
    }
  }

  //* Format date from ISO string
  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MMM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  //* Get commission status display text
  String _getCommissionStatusText(String? status) {
    switch (status?.toLowerCase()) {
      case 'confirmed':
        return 'Selesai';
      case 'valid':
        return 'Berangkat';
      case 'pending':
        return 'Menunggu';
      case 'cancel':
        return 'Batal';
      default:
        return status ?? '-';
    }
  }

  //* Get commission status color
  Color _getCommissionStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'confirmed':
        return Colors.blue;
      case 'valid':
        return Colors.green;
      case 'pending':
        return Colors.black87;
      case 'cancel':
        return Colors.red;
      default:
        return Colors.black87;
    }
  }

  //* Get payment status color
  Color _getPaymentStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.yellow;
      default:
        return Colors.black87;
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
          "Detail Performa Link",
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
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1B75BC)),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Trip Info Section
                  _buildTripInfoSection(),

                  Divider(color: Colors.grey.shade200, thickness: 5, height: 1),

                  //* Tabs + Performance Table Section
                  _buildTabsSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildTripInfoSection() {
    final tripTitle =
        _detailData['tripTitle'] ?? widget.linkData['tripTitle'] ?? '-';
    final tripSlug = _detailData['tripSlug'] ?? '';
    final isExpired = _detailData['isExpired'] ?? false;
    final currentSlug = _detailData['slug'] ?? '';
    final totalCommission = _detailData['totalCommission'] ?? 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tripTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              children: [
                const TextSpan(text: "Estimasi Komisi "),
                TextSpan(
                  text: Formatter.formatPriceWithDecimal(totalCommission),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          //* Display only the current affiliate link
          Builder(
            builder: (context) {
              final link = (tripSlug.isNotEmpty && currentSlug.isNotEmpty)
                  ? _buildAffiliateLink(tripSlug, currentSlug)
                  : '-';

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  //* Link affiliate
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Link affiliate",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () async {
                            await Clipboard.setData(ClipboardData(text: link));
                            _showMessage(
                              "Link berhasil disalin!",
                              success: true,
                            );
                          },
                          child: Text(
                            link,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color.fromRGBO(27, 117, 188, 1),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),

                  //* Status
                  SizedBox(
                    width: 55,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Status",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isExpired ? "Expired" : "Active",
                          style: TextStyle(
                            fontSize: 13,
                            color: isExpired ? Colors.red : Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),

                  //* Renew button (show only when expired)
                  SizedBox(
                    width: 80,
                    child: isExpired
                        ? ElevatedButton(
                            onPressed: _isRenewing ? null : _renewLink,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0096F3),
                              disabledBackgroundColor: const Color(
                                0xFF0096F3,
                              ).withOpacity(0.6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: _isRenewing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    "Renew",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabsSection() {
    return Column(
      children: [
        //* Tab bar
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF1B75BC),
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
            indicatorColor: const Color(0xFF1B75BC),
            indicatorWeight: 2,
            tabs: const [
              Tab(text: "Dibeli Sesuai Link"),
              Tab(text: "Tidak Sesuai Link"),
            ],
          ),
        ),

        //* Tab content - use AnimatedBuilder to switch between tabs
        AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) {
            return _tabController.index == 0
                ? _buildDibeliSesuaiLinkTab()
                : _buildTidakSesuaiLinkTab();
          },
        ),
      ],
    );
  }

  //* Tab 1: "Dibeli Sesuai Link"
  Widget _buildDibeliSesuaiLinkTab() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Performa Link Affiliasimu",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            "Menampilkan link yang di klik / sudah dibeli",
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),

          //* Table header
          Container(
            color: Colors.grey.shade50,
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    "Tanggal",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Status",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    "Status Trip",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    "Komisi",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          //* Table rows
          if (_matchingBookings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  "Belum ada data pembelian",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
              ),
            )
          else
            ..._matchingBookings.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isEven = index % 2 == 1;
              final isPaid = item['status']?.toString().toLowerCase() == 'paid';
              final commission = item['commission'] ?? 0;
              final commissionStatus =
                  item['commissionStatus']?.toString() ?? '';

              return Container(
                color: isEven ? const Color(0xFFE8F1FB) : Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        _formatDate(item['date']?.toString()),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item['status'] ?? '-',
                        style: TextStyle(
                          fontSize: 14,
                          color: _getPaymentStatusColor(item['status']),
                          fontWeight: isPaid
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        _getCommissionStatusText(commissionStatus),
                        style: TextStyle(
                          fontSize: 14,
                          color: _getCommissionStatusColor(commissionStatus),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        Formatter.formatPriceWithDecimal(commission),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  //* Tab 2: "Tidak Sesuai Link"
  Widget _buildTidakSesuaiLinkTab() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Performa Link Affiliasimu",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            "Menampilkan link yang di klik / sudah dibeli",
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),

          //* Table header
          Container(
            color: Colors.grey.shade50,
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    "Tanggal",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Status",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    "Destinasi",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    "Komisi",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          //* Table rows
          if (_nonMatchingBookings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  "Belum ada data",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
              ),
            )
          else
            ..._nonMatchingBookings.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isEven = index % 2 == 1;
              final isPaid = item['status']?.toString().toLowerCase() == 'paid';
              final commission = item['commission'] ?? 0;

              return Container(
                color: isEven ? const Color(0xFFE8F1FB) : Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        _formatDate(item['tripDate']?.toString()),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item['status'] ?? '-',
                        style: TextStyle(
                          fontSize: 14,
                          color: _getPaymentStatusColor(item['status']),
                          fontWeight: isPaid
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        item['tripTitle']?.toString() ?? '-',
                        style: const TextStyle(fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        Formatter.formatPriceWithDecimal(commission),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
