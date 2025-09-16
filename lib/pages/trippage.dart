import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TripPage extends StatelessWidget {
  const TripPage({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = [
      {
        "id": "TB-10092025-001",
        "title": "Open Trip Banda Neira 2D1N",
        "desc": "Explore the Beauty of Indonesia...",
        "price": "Rp 301.560",
        "status": "success",
        "statusText": "Pembayaran Berhasil",
      },
      {
        "id": "TB-10092025-001",
        "title": "Open Trip Banda Neira 2D1N",
        "desc": "Explore the Beauty of Indonesia...",
        "price": "Rp 301.560",
        "status": "failed",
        "statusText": "Pembayaran Gagal",
      },
      {
        "id": "TB-10092025-001",
        "title": "Open Trip Banda Neira 2D1N",
        "desc": "Explore the Beauty of Indonesia...",
        "price": "Rp 301.560",
        "status": "expired",
        "statusText": "Pembayaran Expired",
      },
      {
        "id": "TB-10092025-001",
        "title": "Open Trip Banda Neira 2D1N",
        "desc": "Explore the Beauty of Indonesia...",
        "price": "Rp 301.560",
        "status": "pending",
        "statusText": "Menunggu Pembayaran 52:45",
      },
    ];

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: 50),
          child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: trips.length,
          itemBuilder: (context, index) {
            final trip = trips[index];
            return _buildTripCard(
              id: trip["id"]!,
              title: trip["title"]!,
              desc: trip["desc"]!,
              price: trip["price"]!,
              status: trip["status"]!,
              statusText: trip["statusText"]!,
            );
          },
        ),
      ),
    );
  }

  Widget _buildTripCard({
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
        // borderColor = Colors.blue; // highlight success card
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
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Booking ID : $id",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: id));
                  ScaffoldMessenger.of(_globalKey.currentContext!)
                      .showSnackBar(const SnackBar(
                    content: Text("Booking ID disalin"),
                  ));
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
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
          const SizedBox(height: 8),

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

// Create a global key for snackbar context
final GlobalKey<ScaffoldMessengerState> _globalKey =
    GlobalKey<ScaffoldMessengerState>();
