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

      trips.addAll(
        items.map((b) {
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
                (activePaymentDetail?["status"] ??
                        payment["status"] ??
                        "pending")
                    .toString()
                    .toLowerCase();
          }
          final activePaymentPrice =
              activePaymentDetail?["grossAmount"] ??
              activePaymentDetail?["amount"] ??
              payment["totalAmount"] ??
              0;

          return {
            "bookingId": b["bookingId"],
            "id": b["orderId"]?.toString() ?? "-",
            "title": trip["title"] ?? "Tanpa Judul",
            "desc": trip["subtitle"] ?? "",
            "price": payment["totalAmount"] ?? 0,
            "status": (payment["status"] ?? "pending").toLowerCase(),
            "statusText": payment["status"] ?? "PENDING",
            "activePaymentStatus": activePaymentStatus,
            "activePaymentPrice": activePaymentPrice,
            "image": trip["image"] ?? "",
            "location": trip["location"] ?? "",
            "date": tripDate["date"] ?? "",
            "tripDateStatus": (tripDate["status"] ?? "pending").toLowerCase(),
            "quota": b["quota"] ?? 17,
            "booked": b["booked"] ?? 0,
          };
        }),
      );

      _hasMore = _currentPage < res["pageCount"];
      _isLoading = false;
    });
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

        trips.addAll(
          items.map((b) {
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
            final bool hasPendingDetailMore = paymentDetails.any(
              (d) => (d["status"] ?? "").toString().toUpperCase() == "PENDING",
            );
            final bool isPaymentExpiredMore =
                (payment["status"] ?? "").toString().toUpperCase() == "EXPIRED";
            String activePaymentStatus;
            if (isPaymentExpiredMore && hasPendingDetailMore) {
              activePaymentStatus = "expired";
            } else {
              activePaymentStatus =
                  (activePaymentDetail?["status"] ??
                          payment["status"] ??
                          "pending")
                      .toString()
                      .toLowerCase();
            }
            final activePaymentPrice =
                activePaymentDetail?["grossAmount"] ??
                activePaymentDetail?["amount"] ??
                payment["totalAmount"] ??
                0;

            return {
              "bookingId": b["bookingId"],
              "id": b["orderId"]?.toString() ?? "-",
              "title": trip["title"] ?? "Tanpa Judul",
              "desc": trip["subtitle"] ?? "",
              "price": payment["totalAmount"] ?? 0,
              "status": (payment["status"] ?? "pending").toLowerCase(),
              "statusText": payment["status"] ?? "PENDING",
              "activePaymentStatus": activePaymentStatus,
              "activePaymentPrice": activePaymentPrice,
              "image": trip["image"] ?? "",
              "location": trip["location"] ?? "",
              "date": tripDate["date"] ?? "",
              "tripDateStatus": (tripDate["status"] ?? "pending").toLowerCase(),
              "quota": b["quota"] ?? 0,
              "booked": b["booked"] ?? 0,
            };
          }),
        );

        _currentPage = nextPage;
        _hasMore = _currentPage < res["pageCount"];
      });
    }

    setState(() => _isLoadingMore = false);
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

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: trips.isEmpty
          ? PreferredSize(
              preferredSize: const Size.fromHeight(5),
              child: AppBar(backgroundColor: Colors.white, elevation: 0.5),
            )
          : AppBar(
              scrolledUnderElevation: 0,
              backgroundColor: Colors.white,
              elevation: 0.5,
              title: const Text(
                "Riwayat Trip",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              automaticallyImplyLeading: false,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1.0),
                child: Container(color: Colors.grey.shade300, height: 1),
              ),
              centerTitle: true,
            ),

      body: _isLoading
          ? const SkeletonTripPage()
          : trips.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: trips.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == trips.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final trip = trips[index];

                return _buildTripCard(context: context, trip: trip);
              },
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

  Widget _buildTripCard({
    required BuildContext context,
    required Map<String, dynamic> trip,
  }) {
    final String title = trip["title"] as String;
    final String location =
        trip["location"] as String? ?? trip["desc"] as String;
    final String dateStr = trip["date"] as String? ?? "";
    final dynamic price = trip["price"];
    final String status = trip["status"] as String;
    final String tripDateStatus =
        trip["tripDateStatus"] as String? ?? "pending";
    final String imageUrl = trip["image"] as String? ?? "";

    //* Format date from ISO string to readable format
    String formattedDate = "Maret 15, 2026";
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
            '${months[parsedDate.month]} ${parsedDate.day}, ${parsedDate.year}';
      } catch (e) {
        // Keep default if parsing fails
      }
    }

    final paymentStatus = (status).toString().toLowerCase();
    final tripStatus = (tripDateStatus).toString();

    late String headerBadgeText;
    late Color headerBadgeBgColor;
    late Color headerBadgeTextColor;

    switch (paymentStatus) {
      case "expired":
        headerBadgeText = "Waktu Habis";
        headerBadgeBgColor = const Color(0xFFFFD3CE);
        headerBadgeTextColor = Colors.red;
        break;

      case "pending":
        headerBadgeText = "Menunggu Pembayaran";
        headerBadgeBgColor = const Color(0xFFBCECFF);
        headerBadgeTextColor = Colors.blue;
        break;

      case "paid":
        switch (tripStatus) {
          case "depart":
          case "full":
            headerBadgeText = "Trip Dikonfirmasi Berangkat";
            headerBadgeBgColor = const Color(0xFFDAFFDC);
            headerBadgeTextColor = Colors.green;
            break;

          case "cancel":
            headerBadgeText = "Trip Batal";
            headerBadgeBgColor = const Color(0xFFFF383C);
            headerBadgeTextColor = Colors.white;
            break;

          case "done":
            headerBadgeText = "Trip Selesai";
            headerBadgeBgColor = Colors.grey.shade200;
            headerBadgeTextColor = Colors.black;
            break;

          default:
            headerBadgeText = "";
            headerBadgeBgColor = Colors.transparent;
            headerBadgeTextColor = Colors.transparent;
        }
        break;

      default:
        headerBadgeText = "";
        headerBadgeBgColor = Colors.transparent;
        headerBadgeTextColor = Colors.transparent;
    }

    late String paymentStatusText;
    late Color paymentStatusColor;
    late Color paymentStatusBgColor;

    final activeDetailStatus =
        trip["activePaymentStatus"] as String? ?? paymentStatus;

    switch (activeDetailStatus) {
      case "expired":
        paymentStatusText = "Expired";
        paymentStatusColor = const Color(0xFFFE5E00);
        paymentStatusBgColor = const Color(0xFFFFE6D7);
        break;

      case "pending":
        paymentStatusText = "Menunggu Pembayaran";
        paymentStatusColor = Colors.blue;
        paymentStatusBgColor = Colors.blue.shade50;
        break;

      case "paid":
        paymentStatusText = "Lunas";
        paymentStatusColor = Colors.green;
        paymentStatusBgColor = Colors.green.shade50;
        break;

      default:
        paymentStatusText = "Gagal";
        paymentStatusColor = Colors.black;
        paymentStatusBgColor = Colors.grey.shade200;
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
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Image Header with Status Badge
            Stack(
              children: [
                // Background Image
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    image: imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(imageUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: imageUrl.isEmpty ? Colors.grey.shade300 : null,
                  ),
                  child: imageUrl.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.image,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                        )
                      : null,
                ),

                // Dark overlay gradient
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.3),
                        Colors.black.withValues(alpha: 0.6),
                      ],
                    ),
                  ),
                ),

                // Content overlay
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      if (headerBadgeText.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: headerBadgeBgColor,
                            border: Border.all(color: headerBadgeTextColor),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: headerBadgeTextColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  headerBadgeText,
                                  style: TextStyle(
                                    color: headerBadgeTextColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // Title and Location at bottom
                Positioned(
                  top: 60,
                  left: 16,
                  right: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black45,
                              offset: Offset(0, 1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                shadows: [
                                  Shadow(
                                    color: Colors.black45,
                                    offset: Offset(0, 1),
                                    blurRadius: 4,
                                  ),
                                ],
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

            //* Card Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Date and Participants Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tanggal Trip',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Payment Status and Price Row
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        // Status icon and text
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: paymentStatusBgColor,
                            borderRadius: BorderRadius.circular(10),
                            shape: BoxShape.rectangle,
                          ),
                          child: Icon(
                            activeDetailStatus == "paid"
                                ? Icons.check_circle
                                : activeDetailStatus == "pending"
                                ? Icons.access_time
                                : Icons.cancel,
                            color: paymentStatusColor,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Status Pembayaran',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                paymentStatusText,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: paymentStatusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Price
                        Text(
                          activeDetailStatus != "pending" &&
                                  activeDetailStatus != "paid"
                              ? "Rp -"
                              : Formatter.formatPrice(
                                  status == "paid"
                                      ? price
                                      : (trip["activePaymentPrice"] ?? price),
                                ),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                activeDetailStatus != "pending" &&
                                    activeDetailStatus != "paid"
                                ? const Color(0xFFFE5E00)
                                : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Lihat Detail Button
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Lihat Detail',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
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
