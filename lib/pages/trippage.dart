import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/detail_trippage.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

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

      trips.addAll(items.map((b) {
        final trip = b["trip"] ?? {};
        final payment = b["payment"] ?? {};

        return {
          "bookingId": b["bookingId"],
          "id": b["orderId"]?.toString() ?? "-",
          "title": trip["title"] ?? "Tanpa Judul",
          "desc": trip["subtitle"] ?? "",
          "price": payment["amount"] ?? 0,
          "status": (payment["status"] ?? "pending").toLowerCase(),
          "statusText": payment["status"] ?? "PENDING",
        };
      }));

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

        trips.addAll(items.map((b) {
          final trip = b["trip"] ?? {};
          final payment = b["payment"] ?? {};

          return {
            "bookingId": b["bookingId"],
            "id": b["orderId"]?.toString() ?? "-",
            "title": trip["title"] ?? "Tanpa Judul",
            "desc": trip["subtitle"] ?? "",
            "price": payment["amount"] ?? 0,
            "status": (payment["status"] ?? "pending").toLowerCase(),
            "statusText": payment["status"] ?? "PENDING",
          };
        }));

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
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ));

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: trips.isEmpty
          ? PreferredSize(
              preferredSize: const Size.fromHeight(5),
              child: AppBar(
                backgroundColor: Colors.white,
                elevation: 0.5,
              ),
            )
          : AppBar(
              scrolledUnderElevation: 0,
              backgroundColor: Colors.white,
              elevation: 0.5,
              title: const Text(
                "Riwayat Trip",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              automaticallyImplyLeading: false,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1.0),
                child: Container(
                  color: Colors.grey.shade300,
                  height: 1,
                ),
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

                    return GestureDetector(
                      onTap: () async {
                        final bookingId = trip["bookingId"];
                        if (bookingId == null) return;

                        final detail = await ApiService.getBookingById(bookingId);
                        if (detail != null && context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailTripPage(trip: detail),
                            ),
                          );
                        }
                      },
                      child: _buildTripCard(
                        context: context,
                        id: trip["id"] as String,
                        title: trip["title"] as String,
                        desc: trip["desc"] as String,
                        price: trip["price"],
                        status: trip["status"] as String,
                        statusText: trip["statusText"] as String,
                      ),
                    );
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
    required String id,
    required String title,
    required String desc,
    required dynamic price,
    required String status,
    required String statusText,
  }) {
    Color statusColor;
    switch (status) {
      case "paid":
        statusText = "Berhasil";
        statusColor = Colors.green;
        break;
      case "pending":
        statusText = "Menunggu";
        statusColor = Colors.blue;
        break;
      case "expired":
        statusText = "Expired";
        statusColor = Colors.grey;
        break;
      case "settled":
        statusText = "Selesai";
        statusColor = Colors.black;
        break;
      default:
        statusText = "Gagal";
        statusColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "ID Transaksi : ",
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              ),
              Text(
                id,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(width: 5),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "ID Transaksi disalin",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: Colors.grey,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.copy, size: 14, color: Colors.black54),
                      SizedBox(width: 4),
                      Text("Salin", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                    Text(desc,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54)),
                  ],
                ),
              ),
              Text(
                Formatter.formatPrice(price),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const Divider(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
