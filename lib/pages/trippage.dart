import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_buddies_apps/pages/detail_trippage.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class TripPage extends StatefulWidget {
  const TripPage({super.key});

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  bool _isLoading = true; //* control skeleton visibility
  late List<Map<String, dynamic>> trips;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    //* simulate API request delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      trips = [
        {
          "id": "TB-10092025-001",
          "title": "Open Trip Banda Neira 2D1N",
          "desc": "Explore the Beauty of Indonesia's Spice Islands",
          "price": "Rp 301.560",
          "status": "success",
          "statusText": "Pembayaran Berhasil",
        },
        {
          "id": "TB-10092025-002",
          "title": "Open Trip Pulau Harapan 2D1N",
          "desc": "Explore the Beauty of Indonesia's Spice Islands",
          "price": "Rp 201.560",
          "status": "failed",
          "statusText": "Pembayaran Gagal",
        },
        {
          "id": "TB-10092025-003",
          "title": "Open Trip Pahawang 4D3N",
          "desc": "Explore the Beauty of Indonesia's Spice Islands",
          "price": "Rp 401.560",
          "status": "expired",
          "statusText": "Pembayaran Expired",
        },
        {
          "id": "TB-10092025-004",
          "title": "Open Trip Mandalika 3D2N",
          "desc": "Explore the Beauty of Indonesia's Spice Islands",
          "price": "Rp 501.560",
          "status": "pending",
          "statusText": "Menunggu",
        },
        {
          "id": "TB-10092025-005",
          "title": "Open Trip Dieng 3D2N",
          "desc": "Explore the Beauty of Indonesia's Spice Islands",
          "price": "Rp 301.560",
          "status": "completed",
          "statusText": "Selesai",
        },
      ];

      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark, //* Android: dark icons
        statusBarBrightness: Brightness.light,    //* iOS: dark icons
      ),
    );
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: _isLoading
          ? const SkeletonTripPage()
          : trips.isEmpty
        ? _buildEmptyState()
        : Padding(
        padding: EdgeInsets.only(top: 70),
          child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: trips.length,
          itemBuilder: (context, index) {
            final trip = trips[index];
            return GestureDetector(
              onTap: () {
                //* Navigate to detail page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailTripPage(trip: trip),
                  ),
                );
              },
              child: _buildTripCard(
                context: context,
                id: trip["id"]!,
                title: trip["title"]!,
                desc: trip["desc"]!,
                price: trip["price"]!,
                status: trip["status"]!,
                statusText: trip["statusText"]!,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset("assets/icon_empty.webp", height: 180), // replace with your image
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
    );
  }

  Widget _buildTripCard({
    required BuildContext context,
    required String id,
    required String title,
    required String desc,
    required String price,
    required String status,
    required String statusText,
  }) {
    Color statusColor;
    Color borderColor = Colors.transparent;

    switch (status) {
      case "success":
        statusColor = Colors.green;
        break;
      case "failed":
        statusColor = Colors.red;
        break;
      case "expired":
        statusColor = Colors.grey;
        break;
      case "pending":
        statusColor = Colors.blue;
        break;
      default:
        statusColor = Colors.black;
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
          width: borderColor == Colors.transparent ? 0 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Booking ID + Copy
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                "Booking ID : $id",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              SizedBox(width: 5),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(
                      "Booking ID disalin",
                      style: TextStyle(fontWeight: FontWeight.bold)
                    ),
                    backgroundColor: Colors.grey),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.copy, size: 14, color: Colors.black54),
                      SizedBox(width: 4),
                      Text(
                        "Salin",
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          //* Title + Price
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
                price,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const Divider(height: 22),

          //* Status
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