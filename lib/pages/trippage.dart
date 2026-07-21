import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/detail_trippage.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class TripPage extends StatefulWidget {
  const TripPage({super.key});

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> trips = [];

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  int? _userId;
  int _currentPage = 1;
  final int _pageSize = 10;

  // Tab filter: 'semua' | 'aktif' | 'selesai' | 'batal'
  String _selectedTab = 'semua';

  List<Map<String, dynamic>> get _filteredTrips {
    switch (_selectedTab) {
      case 'aktif':
        return trips
            .where(
              (t) =>
                  (t['activePaymentStatus'] as String? ?? '') == 'pending' ||
                  (t['status'] as String? ?? '') == 'pending' ||
                  (t['status'] as String? ?? '') == 'partial',
            )
            .toList();
      case 'selesai':
        return trips
            .where((t) => (t['status'] as String? ?? '') == 'paid')
            .toList();
      case 'batal':
        return trips
            .where(
              (t) =>
                  (t['status'] as String? ?? '') == 'expired' ||
                  ((t['activePaymentStatus'] as String? ?? '') == 'expired' &&
                      (t['status'] as String? ?? '') != 'partial' &&
                      (t['status'] as String? ?? '') != 'paid'),
            )
            .toList();
      default:
        return trips;
    }
  }

  @override
  void initState() {
    super.initState();
    _init();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !_isLoadingMore &&
          _hasMore) {
        _fetchMore();
      }
    });

    AnalyticsService.logViewTripHistory();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Helper: map a raw booking item to the display map
  Map<String, dynamic> _mapBooking(Map<String, dynamic> b) {
    final trip = b["trip"] ?? {};
    final payment = b["payment"] ?? {};
    final tripDate = b["tripDate"] ?? {};
    final paymentDetails = payment["details"] as List<dynamic>? ?? [];

    dynamic activePaymentDetail;
    if (paymentDetails.isNotEmpty) {
      activePaymentDetail = paymentDetails.reduce((a, b) {
        final statusA = a["status"]?.toString().toLowerCase() ?? "";
        final statusB = b["status"]?.toString().toLowerCase() ?? "";
        if (statusA == "pending" && statusB != "pending") return a;
        if (statusA != "pending" && statusB == "pending") return b;
        final dateA =
            DateTime.tryParse(a["createdAt"]?.toString() ?? "") ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final dateB =
            DateTime.tryParse(b["createdAt"]?.toString() ?? "") ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return dateA.isAfter(dateB) ? a : b;
      });
    }

    final bool hasPendingDetail = paymentDetails.any(
      (d) => (d["status"] ?? "").toString().toUpperCase() == "PENDING",
    );
    final bool isPaymentExpired =
        (payment["status"] ?? "").toString().toUpperCase() == "EXPIRED";

    String activePaymentStatus;
    if (isPaymentExpired && hasPendingDetail) {
      activePaymentStatus = "expired";
    } else {
      activePaymentStatus =
          (activePaymentDetail?["status"] ?? payment["status"] ?? "pending")
              .toString()
              .toLowerCase();
    }

    final activePaymentPrice =
        activePaymentDetail?["grossAmount"] ??
        activePaymentDetail?["amount"] ??
        payment["totalAmount"] ??
        0;

    // Extract expiryDate from the active pending detail (sinkron dengan detail_trippage)
    String? expiryDate;
    if (paymentDetails.isNotEmpty) {
      final pendingDetails = paymentDetails
          .where((d) => d["status"]?.toString().toLowerCase() == "pending")
          .toList();
      if (pendingDetails.isNotEmpty) {
        pendingDetails.sort((a, b) {
          final dateA =
              DateTime.tryParse(a["createdAt"]?.toString() ?? "") ??
              DateTime.fromMillisecondsSinceEpoch(0);
          final dateB =
              DateTime.tryParse(b["createdAt"]?.toString() ?? "") ??
              DateTime.fromMillisecondsSinceEpoch(0);
          return dateB.compareTo(dateA);
        });
        String? createdAtString = pendingDetails.first["createdAt"]?.toString();
        if (createdAtString == null || createdAtString.isEmpty) {
          createdAtString = b["createdAt"]?.toString();
        }

        if (createdAtString != null && createdAtString.isNotEmpty) {
          final createdAt = DateTime.tryParse(createdAtString);
          if (createdAt != null) {
            expiryDate = createdAt
                .add(const Duration(minutes: 45))
                .toIso8601String();
          }
        }
      }
    }

    // Fallback jika tidak ada pending detail tapi butuh expiry
    if ((expiryDate == null || expiryDate.isEmpty) && b["createdAt"] != null) {
      final createdAt = DateTime.tryParse(b["createdAt"].toString());
      if (createdAt != null) {
        expiryDate = createdAt
            .add(const Duration(minutes: 45))
            .toIso8601String();
      }
    }

    return {
      "bookingId": b["bookingId"],
      "id": b["orderId"]?.toString() ?? "-",
      "title": trip["title"] ?? "Tanpa Judul",
      "desc": trip["subtitle"] ?? "",
      "price": payment["totalAmount"] ?? 0,
      "dpAmount": payment["dpAmount"] ?? 0,
      "repaymentAmount": payment["repaymentAmount"] ?? 0,
      "dpPaymentStatus": (payment["dpPaymentStatus"] ?? "")
          .toString()
          .toUpperCase(),
      "repaymentStatus": (payment["repaymentStatus"] ?? "")
          .toString()
          .toUpperCase(),
      "dpRepaymentDueDate": payment["dpRepaymentDueDate"]?.toString() ?? "",
      "status": (payment["status"] ?? "pending").toLowerCase(),
      "statusText": payment["status"] ?? "PENDING",
      "activePaymentStatus": activePaymentStatus,
      "activePaymentPrice": activePaymentPrice,
      "paymentScheme": (b["paymentScheme"] ?? "FULL").toString().toUpperCase(),
      "dpRepaymentDaysBefore": trip["dpRepaymentDaysBefore"],
      "expiryDate": expiryDate,
      "image": trip["image"] ?? "",
      "location": trip["location"] ?? "",
      "date": tripDate["date"] ?? "",
      "tripDateStatus": (tripDate["status"] ?? "pending").toLowerCase(),
      "quota": b["quota"] ?? 17,
      "booked": b["booked"] ?? 0,
      "hasActiveCheckout": paymentDetails.any(
        (d) =>
            d["status"]?.toString().toLowerCase() == "pending" &&
            d["xenditInvoiceUrl"] != null,
      ),
    };
  }

  Future<void> _fetchInitial() async {
    if (_userId == null) return;

    final int userId = _userId!;

    setState(() {
      _isLoading = true;
      _currentPage = 1;
      trips.clear();
      _hasMore = true;
    });

    final res = await ApiService.getBookingHistoryPaged(
      userId: userId,
      page: _currentPage,
      pageSize: _pageSize,
    );

    if (res == null) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() {
      final items = List<Map<String, dynamic>>.from(res["items"]);
      trips.addAll(items.map(_mapBooking));
      _hasMore = _currentPage < res["pageCount"];
      _isLoading = false;
    });

    if (_filteredTrips.length < _pageSize && _hasMore) {
      _fetchMore();
    }
  }

  Future<void> _fetchMore() async {
    if (_userId == null || _isLoadingMore || !_hasMore) return;

    final int userId = _userId!;

    setState(() => _isLoadingMore = true);

    final nextPage = _currentPage + 1;

    final res = await ApiService.getBookingHistoryPaged(
      userId: userId,
      page: nextPage,
      pageSize: _pageSize,
    );

    if (res != null) {
      setState(() {
        final items = List<Map<String, dynamic>>.from(res["items"]);
        trips.addAll(items.map(_mapBooking));
        _currentPage = nextPage;
        _hasMore = _currentPage < res["pageCount"];
      });
    }

    setState(() => _isLoadingMore = false);

    if (_filteredTrips.length < _pageSize && _hasMore) {
      _fetchMore();
    }
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");

    if (userId == null) {
      setState(() {
        _isLoading = false;
        trips = [];
      });
      return;
    }

    _userId = userId;
    await _fetchInitial();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );

    final filteredTrips = _filteredTrips;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Riwayat Trip",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        automaticallyImplyLeading: false,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Column(
            children: [
              Container(color: Colors.grey.shade200, height: 1),
              SizedBox(
                height: 43,
                child: Row(
                  children: [
                    _buildTab('semua', 'Semua'),
                    _buildTab('aktif', 'Aktif'),
                    _buildTab('selesai', 'Selesai'),
                    _buildTab('batal', 'Batal'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      body: _isLoading
          ? const SkeletonTripPage()
          : trips.isEmpty
          ? _buildEmptyState()
          : filteredTrips.isEmpty
          ? _buildEmptyFilterState()
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: filteredTrips.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == filteredTrips.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final trip = filteredTrips[index];

                return _TripCardWidget(
                  key: ValueKey(trip["bookingId"]),
                  trip: trip,
                );
              },
            ),
    );
  }

  Widget _buildTab(String tabKey, String label) {
    final bool isActive = _selectedTab == tabKey;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedTab = tabKey);
          if (_filteredTrips.length < _pageSize &&
              _hasMore &&
              !_isLoadingMore) {
            _fetchMore();
          }
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? Colors.blue.shade600 : Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 2.5,
              decoration: BoxDecoration(
                color: isActive ? Colors.blue.shade600 : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyFilterState() {
    final Map<String, String> labels = {
      'aktif': 'Tidak ada trip aktif',
      'selesai': 'Belum ada trip selesai',
      'batal': 'Tidak ada trip yang batal',
    };
    final String message = labels[_selectedTab] ?? 'Tidak ada data';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 72, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/icons/icon_empty.webp", height: 180),
            const SizedBox(height: 16),
            const Text(
              "Belum Ada Riwayat Pesanan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Semua perjalananmu akan tercatat di sini setelah kamu melakukan pemesanan.",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stateful card widget dengan countdown timer tersendiri
// ---------------------------------------------------------------------------

class _TripCardWidget extends StatefulWidget {
  final Map<String, dynamic> trip;

  const _TripCardWidget({super.key, required this.trip});

  @override
  State<_TripCardWidget> createState() => _TripCardWidgetState();
}

class _TripCardWidgetState extends State<_TripCardWidget> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    final activeStatus = widget.trip["activePaymentStatus"] as String? ?? "";
    if (activeStatus == "pending") {
      _updateRemaining();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _updateRemaining();
        if (_remaining.inSeconds <= 0) {
          _timer?.cancel();
        }
      });
    }
  }

  /// Sinkron dengan detail_trippage.dart: baca expiryDate dari pending detail
  void _updateRemaining() {
    final expiryStr = widget.trip["expiryDate"] as String?;
    if (expiryStr != null && expiryStr.isNotEmpty) {
      try {
        final expiry = DateTime.parse(expiryStr).toLocal();
        final now = DateTime.now();
        final diff = expiry.difference(now);
        if (mounted) {
          setState(() {
            _remaining = diff.isNegative ? Duration.zero : diff;
          });
        }
        return;
      } catch (_) {}
    }
    if (mounted) setState(() => _remaining = Duration.zero);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _countdownText {
    final h = _remaining.inHours;
    final m = _remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (h > 0) {
      return "${h.toString().padLeft(2, '0')}:$m:$s";
    }
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    final String title = trip["title"] as String;
    final String location =
        trip["location"] as String? ?? trip["desc"] as String;
    final String dateStr = trip["date"] as String? ?? "";
    final dynamic price = trip["price"];
    final dynamic dpAmount = trip["dpAmount"] ?? 0;
    final String status = trip["status"] as String;
    final String tripDateStatus =
        trip["tripDateStatus"] as String? ?? "pending";
    final String imageUrl = trip["image"] as String? ?? "";
    final String paymentScheme = trip["paymentScheme"] as String? ?? "FULL";
    final bool isDp = paymentScheme == "DP";

    //* Format date
    String formattedDate = "";
    if (dateStr.isNotEmpty) {
      try {
        final DateTime parsedDate = DateTime.parse(dateStr);
        final List<String> months = [
          '',
          'Januari',
          'Februari',
          'Maret',
          'April',
          'Mei',
          'Juni',
          'Juli',
          'Agustus',
          'September',
          'Oktober',
          'November',
          'Desember',
        ];
        formattedDate =
            '${parsedDate.day} ${months[parsedDate.month]} ${parsedDate.year}';
      } catch (_) {}
    }

    final paymentStatus = status.toLowerCase();
    final tripStatus = tripDateStatus;
    final activeDetailStatus =
        trip["activePaymentStatus"] as String? ?? paymentStatus;
    final bool isPending = activeDetailStatus == "pending";
    final bool hasActiveCheckout = trip["hasActiveCheckout"] == true;

    final String dpPaymentStatus = trip["dpPaymentStatus"] as String? ?? "";
    final String repaymentStatus = trip["repaymentStatus"] as String? ?? "";
    final dynamic repaymentAmount = trip["repaymentAmount"] ?? 0;

    final bool isWaitingPelunasan =
        isDp &&
        dpPaymentStatus == "PAID" &&
        (repaymentStatus == "PENDING" ||
            repaymentStatus == "" ||
            paymentStatus == "partial") &&
        paymentStatus != "paid" &&
        paymentStatus != "expired";

    final bool isExpired =
        activeDetailStatus == "expired" && !isWaitingPelunasan;

    // Hitung H-X untuk pelunasan: dari dpRepaymentDaysBefore
    String hDayText = "";
    if (isWaitingPelunasan) {
      final dpDays = trip["dpRepaymentDaysBefore"];
      if (dpDays != null) {
        hDayText = "H-$dpDays";
      }
    }

    // ── Badge ──────────────────────────────────────────────────────────────
    late String headerBadgeText;
    late Color headerBadgeBgColor;
    late Color headerBadgeTextColor;
    late Color headerBadgeBorderColor;

    if (isWaitingPelunasan && isPending && hasActiveCheckout) {
      headerBadgeText = "Menunggu Pembayaran";
      headerBadgeBgColor = const Color(0xFFF97316);
      headerBadgeTextColor = Colors.white;
      headerBadgeBorderColor = Colors.transparent;
    } else if (isWaitingPelunasan) {
      // Biru — Menunggu Pelunasan
      headerBadgeText = "Menunggu Pelunasan";
      headerBadgeBgColor = const Color(0xFF4285F4);
      headerBadgeTextColor = Colors.white;
      headerBadgeBorderColor = Colors.transparent;
    } else if (isPending) {
      headerBadgeText = isDp ? "Menunggu Pembayaran DP" : "Menunggu Pembayaran";
      headerBadgeBgColor = isDp
          ? const Color(0xFFE53935)
          : const Color(0xFFF97316);
      headerBadgeTextColor = Colors.white;
      headerBadgeBorderColor = Colors.transparent;
    } else if (isExpired) {
      headerBadgeText = "Expired";
      headerBadgeBgColor = Colors.grey.shade200;
      headerBadgeTextColor = Colors.grey.shade600;
      headerBadgeBorderColor = Colors.grey.shade300;
    } else {
      switch (paymentStatus) {
        case "paid":
        case "partial":
          switch (tripStatus) {
            case "depart":
            case "full":
              headerBadgeText = "Trip Dikonfirmasi Berangkat";
              headerBadgeBgColor = const Color(0xFFE8F5E9);
              headerBadgeTextColor = const Color(0xFF2E7D32);
              headerBadgeBorderColor = const Color(0xFFA5D6A7);
              break;
            case "cancel":
              headerBadgeText = "Trip Batal";
              headerBadgeBgColor = Colors.grey.shade200;
              headerBadgeTextColor = Colors.grey.shade600;
              headerBadgeBorderColor = Colors.grey.shade300;
              break;
            case "done":
              headerBadgeText = "Trip Selesai";
              headerBadgeBgColor = const Color(0xFFE8F5E9);
              headerBadgeTextColor = const Color(0xFF2E7D32);
              headerBadgeBorderColor = const Color(0xFFA5D6A7);
              break;
            default:
              headerBadgeText = "Pembayaran Sukses";
              headerBadgeBgColor = const Color(0xFFE8F5E9);
              headerBadgeTextColor = const Color(0xFF2E7D32);
              headerBadgeBorderColor = const Color(0xFFA5D6A7);
          }
          break;
        default:
          headerBadgeText = "";
          headerBadgeBgColor = Colors.transparent;
          headerBadgeTextColor = Colors.transparent;
          headerBadgeBorderColor = Colors.transparent;
      }
    }

    // ── Card colors & footer ───────────────────────────────────────────────
    Color cardBorderColor = Colors.grey.shade200;
    Color cardBgColor;
    String footerActionText;
    Color footerColor;

    if (isExpired) {
      cardBgColor = Colors.grey.shade50;
      footerActionText = "Lihat Detail";
      footerColor = Colors.grey.shade500;
    } else if (isWaitingPelunasan) {
      // Biru — Menunggu Pelunasan
      cardBgColor = const Color(0xFFF5F9FF);
      cardBorderColor = const Color(0xFFBBDEFB);
      footerActionText = "Bayar Pelunasan";
      footerColor = const Color(0xFF1565C0);
    } else if (isPending) {
      cardBgColor = isDp ? const Color(0xFFFFF8F8) : Colors.white;
      cardBorderColor = isDp ? const Color(0xFFFFCDD2) : Colors.grey.shade200;
      footerActionText = isDp ? "Bayar DP Sekarang" : "Lihat Tagihan";
      footerColor = isDp ? const Color(0xFFC62828) : Colors.blue.shade600;
    } else {
      cardBgColor = Colors.white;
      footerActionText = "Lihat Detail";
      footerColor = Colors.blue.shade600;
    }

    // ── Price display ──────────────────────────────────────────────────────
    String priceDisplay;
    Color priceColor;
    if (isExpired) {
      priceDisplay = Formatter.formatPrice(price);
      priceColor = Colors.grey.shade400;
    } else if (activeDetailStatus == "paid") {
      priceDisplay = Formatter.formatPrice(price);
      priceColor = const Color(0xFF2E7D32);
    } else if (isWaitingPelunasan) {
      priceDisplay = Formatter.formatPrice(
        trip["repaymentAmount"] ?? trip["activePaymentPrice"] ?? price,
      );
      priceColor = const Color(0xFF1565C0); // Biru — Menunggu Pelunasan
    } else {
      priceDisplay = Formatter.formatPrice(trip["activePaymentPrice"] ?? price);
      priceColor = isDp ? const Color(0xFFC62828) : const Color(0xFFC65D00);
    }

    return InkWell(
      onTap: () async {
        final bookingId = trip["bookingId"];
        if (bookingId == null) return;
        final detail = await ApiService.getBookingById(bookingId);
        if (detail != null && context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailTripPage(trip: detail)),
          );
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* ── Image Header ───────────────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Stack(
                children: [
                  // Image
                  SizedBox(
                    height: 112,
                    width: double.infinity,
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            height: 112,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            color: isExpired
                                ? Colors.grey.withValues(alpha: 0.6)
                                : null,
                            colorBlendMode: isExpired
                                ? BlendMode.saturation
                                : BlendMode.dst,
                          )
                        : Container(
                            color: Colors.grey.shade300,
                            child: Center(
                              child: Icon(
                                Icons.image,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ),
                  ),

                  // Gradient overlay
                  Container(
                    height: 112,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          Colors.black.withValues(alpha: 0.70),
                        ],
                      ),
                    ),
                  ),

                  // Badge + countdown/H-X pill (top-left)
                  if (headerBadgeText.isNotEmpty)
                    Positioned(
                      top: 10,
                      left: 10,
                      right: 10,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: headerBadgeBgColor,
                              border: Border.all(color: headerBadgeBorderColor),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isPending || isWaitingPelunasan)
                                  Icon(
                                    Icons.access_time_rounded,
                                    color: headerBadgeTextColor,
                                    size: 11,
                                  )
                                else if (isExpired)
                                  Icon(
                                    Icons.cancel,
                                    color: headerBadgeTextColor,
                                    size: 11,
                                  )
                                else
                                  Icon(
                                    paymentStatus == "paid" &&
                                            tripStatus != "cancel"
                                        ? Icons.check_circle
                                        : Icons.cancel,
                                    color: headerBadgeTextColor,
                                    size: 11,
                                  ),
                                const SizedBox(width: 4),
                                Text(
                                  headerBadgeText,
                                  style: TextStyle(
                                    color: headerBadgeTextColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                // H-X pill — diletakkan menyatu di dalam badge Menunggu Pelunasan
                                if (isWaitingPelunasan &&
                                    hDayText.isNotEmpty &&
                                    !(isPending && hasActiveCheckout)) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF225ED9),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      hDayText,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                                // Countdown pill — diletakkan menyatu di dalam badge
                                if (isPending &&
                                    hasActiveCheckout &&
                                    _remaining.inSeconds > 0) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDp && !isWaitingPelunasan
                                          ? const Color(0xFFC62828)
                                          : const Color(0xFFC65D00),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _countdownText,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Title & location (bottom)
                  Positioned(
                    bottom: 10,
                    left: 12,
                    right: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: isExpired
                                ? Colors.grey.shade300
                                : Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: isExpired
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade300,
                              size: 12,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                location,
                                style: TextStyle(
                                  color: isExpired
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade300,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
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

            //* ── Card Body ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Column(
                children: [
                  // Date + Price row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left: Tanggal + (DP Lunas untuk pelunasan)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TANGGAL TRIP',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formattedDate,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isExpired
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade800,
                            ),
                          ),
                          // DP Lunas row — hanya untuk pelunasan
                          if (isWaitingPelunasan) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  size: 12,
                                  color: Color(0xFF2E7D32),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'DP ${Formatter.formatPrice(dpAmount)} Lunas',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),

                      // Right: Pelunasan => total + sisa pelunasan (biru)
                      //        DP pending => total + tagihan DP (merah)
                      //        Otherwise => label + harga biasa
                      if (isWaitingPelunasan)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Total: ${Formatter.formatPrice(price)}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 1),
                            const Text(
                              'SISA PELUNASAN',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1565C0),
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              Formatter.formatPrice(repaymentAmount),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1565C0),
                              ),
                            ),
                          ],
                        )
                      else if (isDp && isPending)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Total: ${Formatter.formatPrice(price)}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 1),
                            const Text(
                              'TAGIHAN DP',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFC62828),
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              Formatter.formatPrice(dpAmount),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFC62828),
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              (activeDetailStatus == 'paid'
                                      ? 'TOTAL DIBAYAR'
                                      : 'TOTAL TAGIHAN')
                                  .toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: isPending && !isExpired
                                    ? const Color(0xFFC65D00)
                                    : Colors.grey.shade500,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              priceDisplay,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: priceColor,
                                decoration: isExpired
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Divider
                  Container(
                    height: 1,
                    color: isExpired
                        ? Colors.grey.shade200
                        : isWaitingPelunasan
                        ? const Color(0xFFBBDEFB)
                        : isDp && isPending
                        ? const Color(0xFFFFCDD2)
                        : Colors.grey.shade100,
                  ),

                  // Footer action row
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          footerActionText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: footerColor,
                          ),
                        ),
                        Icon(
                          (isDp && isPending) || isWaitingPelunasan
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: footerColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
