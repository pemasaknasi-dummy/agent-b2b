import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/feedback.dart';
import 'package:travel_buddies_apps/src/payment_webview.dart';
import 'package:travel_buddies_apps/widgets/participant_data.dart';
import 'package:url_launcher/url_launcher.dart';

const Map<String, String> _paymentMethodTitles = {
  "QRIS": "QR Code",
  "SHOPEEPAY": "E-Wallet",
  "ASTRAPAY": "E-Wallet",
  "OVO": "E-Wallet",
  "LINKAJA": "E-Wallet",
  "BCA": "Virtual Account",
  "BRI": "Virtual Account",
  "MANDIRI": "Virtual Account",
  "BNI": "Virtual Account",
  "PERMATA": "Virtual Account",
  "BSI": "Virtual Account",
  "CIMB": "Virtual Account",
  "BJB": "Virtual Account",
  "SAHABAT_SAMPOERNA": "Virtual Account",
  "INDOMARET": "Mitra/Agen",
  "AKULAKU": "PayLater",
};

class DetailTripPage extends StatefulWidget implements PreferredSizeWidget {
  final Map<String, dynamic> trip;
  final bool showBack;

  const DetailTripPage({
    super.key,
    required this.trip,
    this.showBack = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<DetailTripPage> createState() => _DetailTripPageState();
}

class _DetailTripPageState extends State<DetailTripPage> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();

    // TODO: bisa ganti dengan waktu expired dari API
    if (widget.trip["status"]?.toLowerCase() == "pending") {
      _startCountdown();
    }
  }

  void _startCountdown() {
    _updateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateRemaining();
      if (_remaining.inSeconds <= 0) {
        timer.cancel();
        //* Optional: Show dialog or refresh page when expired
        setState(() {});
      }
    });
  }

  void _updateRemaining() {
    try {
      //* Get createdAt from trip data
      final createdAtString = widget.trip["createdAt"];
      
      if (createdAtString != null && createdAtString.toString().isNotEmpty) {
        //* Parse createdAt and add 45 minutes
        final createdAt = DateTime.parse(createdAtString.toString());
        final expiryTime = createdAt.add(const Duration(minutes: 45));
        
        //* Calculate remaining time
        final now = DateTime.now();
        final remaining = expiryTime.difference(now);
        
        setState(() {
          _remaining = remaining.isNegative ? Duration.zero : remaining;
        });
      }
    } catch (e) {
      debugPrint("Error calculating countdown: $e");
      setState(() {
        _remaining = Duration.zero;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse("whatsapp://send?phone=6281382471642");

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      //* fallback to wa.me if app not installed
      final fallbackUri = Uri.parse("https://wa.me/6281382471642");
      await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    int parseIntSafe(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final booking = widget.trip;
    final paymentMethodId = booking["payment"]?["method"];
    final paymentMethodLabel = _mapPaymentMethod(paymentMethodId);
    final paymentMethodName = _formatPaymentMethod(paymentMethodId);
    final participants = (booking["bookingParticipants"] as List?)
          ?.map<Map<String, dynamic>>((bp) {
        final participant = bp["participant"] ?? {};
        final meeting = bp["meetingPoints"] ?? {};

        return {
          "name": participant["name"],
          "email": participant["email"],
          "phone": participant["phone"],
          "meetingPoint": meeting["location"],
          "meetingTime": meeting["time"],
        };
      }).toList() ??
      [];
    final bool hasFeedback = booking["hasFeedback"] == true;
    final bool hasDocumentation = booking["hasDocumentation"] == true;
    final averageRating = parseIntSafe(booking["averageRating"] ?? 0);
    final Map<String, dynamic> trip =
        (booking["trip"] is Map<String, dynamic>) ? booking["trip"] : {};
    final int slots = int.tryParse(booking["slots"].toString()) ?? 1;
    final String status = booking["status"] ?? "";
    final String statusText = _getStatusText(status);
    
    //* Calculate trip unit price for display purposes
    final tripPromo = parseIntSafe(trip["promoPrice"]);
    final tripBase = parseIntSafe(trip["price"]);
    final int tripUnitPrice = (tripPromo > 0) ? tripPromo : tripBase;

    //* total for main trip (price * slots) - used for display
    final int totalTripPrice = tripUnitPrice * slots;

    //* additionalOrder and additionalPrices are needed for display
    final additionalOrder = booking["additionalOrder"] as List<dynamic>? ?? [];
    final additionalPrices = (trip["destinations"] != null &&
            (trip["destinations"] as List).isNotEmpty)
        ? (trip["destinations"][0]["additional_prices"] as List<dynamic>? ?? [])
        : <dynamic>[];

    //* Extract discount items and unique number from items array
    final items = booking["items"] as List<dynamic>? ?? [];
    final discountItems = items.where((item) {
      final name = item["name"]?.toString().toLowerCase() ?? "";
      final price = parseIntSafe(item["price"]);
      return name.contains("promo") || price < 0;
    }).toList();
    final uniqueNumberItem = items.firstWhere(
      (item) => item["name"]?.toString().toLowerCase() == "unique number",
      orElse: () => null,
    );

    //* Use amount from API if available, otherwise calculate manually
    int finalPrice;
    if (booking["amount"] != null) {
      //* Use total price from backend API
      finalPrice = parseIntSafe(booking["amount"]);
    } else {
      //* Fallback: calculate manually if amount is not provided
      //* calculate total add-ons price
      int totalAddOnsPrice = 0;

      for (final item in additionalOrder) {
        final additionalId = item["additionalId"];
        final quantity = (item["quantity"] is int)
            ? item["quantity"] as int
            : int.tryParse(item["quantity"]?.toString() ?? "1") ?? 1;

        //* find matching additional price
        final matching = additionalPrices.firstWhere(
          (p) => p["additionalId"] == additionalId,
          orElse: () => null,
        );

        if (matching != null) {
          final pPromo = parseIntSafe(matching["promoPrice"]);
          final pBase = parseIntSafe(matching["price"]);
          final unitPrice = (pPromo > 0) ? pPromo : pBase;
          totalAddOnsPrice += unitPrice * quantity;
        }
      }

      //* final total (int)
      finalPrice = totalTripPrice + totalAddOnsPrice;
    }

    Color statusColor;
    switch (status.toLowerCase()) {
      case "paid":
        statusColor = Colors.green;
        break;
      case "pending":
        statusColor = Colors.blue;
        break;
      case "expired":
        statusColor = Colors.grey;
        break;
      case "settled":
        statusColor = Colors.black;
        break;
      default:
        statusColor = Colors.red;
    }

    //* format waktu mm:ss
    String countdownText =
        "${_remaining.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_remaining.inSeconds.remainder(60).toString().padLeft(2, '0')}";

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          trip["title"] ?? "-",
          style: const TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        leading: widget.showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            //* Countdown Bar will appear if status "Pending"
            if (status.toLowerCase() == "pending")
              Container(
                width: double.infinity,
                color: _remaining.inSeconds > 0 ? Colors.blue : Colors.red,
                padding: const EdgeInsets.all(8),
                child: Center(
                  child: Text(
                    _remaining.inSeconds > 0
                        ? "Menunggu Pembayaran $countdownText"
                        : "Waktu Pembayaran Habis",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

            //* Detail Card
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //* Detail Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "ID Transaksi",
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Text(
                                "Status Pembayaran",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${booking["orderId"] ?? 0}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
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
                          
                          const Divider(height: 32),

                          const Text(
                            "Detail Pembelian",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: (trip["image"] != null && trip["image"].toString().isNotEmpty)
                                    ? Image.network(
                                        trip["image"],
                                        width: 80,
                                        height: 90,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Image.asset(
                                            "assets/empty_image.webp",
                                            width: 80,
                                            height: 90,
                                            fit: BoxFit.cover,
                                          );
                                        },
                                      )
                                    : Image.asset(
                                        "assets/empty_image.webp",
                                        width: 80,
                                        height: 90,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.calendar_today,
                                              size: 14, color: Colors.black54),
                                          const SizedBox(width: 4),
                                          Text(_formatDate(trip["date"])),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      trip["title"] ?? "",
                                      style: const TextStyle(
                                          fontSize: 13, fontWeight: FontWeight.w400),
                                    ),
                                    Text(
                                      trip["subtitle"] ?? "",
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          //* Daftar Peserta
                          if (participants.isNotEmpty)
                            ParticipantData(participants: participants),

                          const SizedBox(height: 16),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 1,
                                child: Text(
                                  "Metode Pembayaran",
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),

                              Expanded(
                                flex: 1,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      paymentMethodLabel == "Virtual Account"
                                          ? "Bank $paymentMethodName"
                                          : paymentMethodName,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.right,
                                      softWrap: true,
                                    ),
                                    Text(
                                      paymentMethodLabel,
                                      textAlign: TextAlign.right,
                                      softWrap: true,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          //* Harga Open Trip
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Harga Open Trip",
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        children: [
                                          TextSpan(text: trip["title"] ?? "-"),
                                          if (slots > 0) ...[
                                            const TextSpan(text: " "),
                                            TextSpan(
                                              text: "(x$slots)",
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                Formatter.formatPrice(totalTripPrice),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          //* Harga Additional
                          const Text(
                            "Harga Additional",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),

                          const SizedBox(height: 4),

                          if (additionalOrder.isEmpty)
                            const Text("Tidak ada aktivitas tambahan yang dipilih.")
                          else
                            //* FIXED List.generate with spread operator
                            ...List.generate(additionalOrder.length, (index) {
                              final item = additionalOrder[index];
                              final quantity = (item["quantity"] is int)
                                  ? item["quantity"] as int
                                  : int.tryParse(item["quantity"]?.toString() ?? "1") ?? 1;
                              final additionalId = item["additionalId"];
                              final matching = additionalPrices.firstWhere(
                                (p) => p["additionalId"] == additionalId,
                                orElse: () => null,
                              );

                              final pPromo = parseIntSafe(matching?["promoPrice"]);
                              final pBase = parseIntSafe(matching?["price"]);
                              final unitPrice = (pPromo > 0) ? pPromo : pBase;
                              final totalAddOnsPrice = unitPrice * quantity;

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(left: 8),
                                      child: Row(
                                        children: [
                                          Text("• ${item['name']} "),
                                          Text(
                                            "(x${item['quantity']})",
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      Formatter.formatPrice(totalAddOnsPrice),
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              );
                            }),

                          const SizedBox(height: 16),

                          //* Display Discount/Voucher items
                          if (discountItems.isNotEmpty) ...[
                            const Text(
                              "Diskon",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            ...List.generate(discountItems.length, (index) {
                              final item = discountItems[index];
                              final discountPrice = parseIntSafe(item["price"]);
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Text(
                                        "• ${item['name']}",
                                        style: const TextStyle(color: Colors.green),
                                      ),
                                    ),
                                    Text(
                                      Formatter.formatPrice(discountPrice),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],

                          const SizedBox(height: 16),

                          //* Display Unique Number
                          if (uniqueNumberItem != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Nomor Unik",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  Formatter.formatPrice(parseIntSafe(uniqueNumberItem["price"])),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],

                          const Divider(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Harga",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                Formatter.formatPrice(finalPrice),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // TODO: Feedback (only show after 48 hours of payment)
                    if (status.toLowerCase() == "paid" && hasDocumentation)
                      hasFeedback
                          ? Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  )
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Rating Trip",
                                    style: TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),

                                  //* Show Stars for averageRating
                                  Row(
                                    children: List.generate(5, (i) {
                                      return Icon(
                                        i < averageRating
                                            ? Icons.star
                                            : Icons.star_border,
                                        color: Colors.orange,
                                        size: 32,
                                      );
                                    }),
                                  ),

                                  const SizedBox(height: 12),

                                  //* Button Lihat Detail
                                  GestureDetector(
                                    onTap: () {
                                      // Navigator.push(
                                      //   context,
                                      //   MaterialPageRoute(
                                      //     builder: (_) => FeedBack(
                                      //       bookingId: booking["bookingId"],
                                      //       tripTitle: booking["trip"]["title"] ?? "",
                                      //       tripType: booking["trip"]["type"] ?? "",
                                      //       date: DateTime.tryParse(
                                      //               booking["tripDate"]?["date"] ?? "") ??
                                      //           DateTime.now(),
                                      //       crews: booking["tripDate"]?["crews"] ?? [],
                                      //       userName: booking["user"]?["name"] ?? "",
                                      //       userPhone: booking["user"]?["phone"] ?? "",
                                      //       readOnly: true,
                                      //     ),
                                      //   ),
                                      // );
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(vertical: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        "Lihat Detail",
                                        style: TextStyle(
                                            color: Colors.blue,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: const DecorationImage(
                                  image: AssetImage("assets/bg_feedback.webp"),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 270,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Ceritakan Pengalamanmu",
                                          style: TextStyle(
                                              fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        const Text(
                                          "Bagikan feedback perjalananmu dan dapatkan dokumentasi foto liburan spesial dari Travelbuddies.",
                                          style: TextStyle(fontSize: 10),
                                        ),
                                        const SizedBox(height: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8, horizontal: 24),
                                          ),
                                          onPressed: () {
                                            final bookingId = booking["bookingId"] ?? 0;
                                            final trip = booking["trip"] ?? {};
                                            final tripDate = booking["tripDate"] ?? {};
                                            final user = booking["user"] ?? {};

                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => FeedBack(
                                                  bookingId: bookingId,
                                                  tripTitle: trip["title"] ?? "",
                                                  tripType: trip["type"] ?? "",
                                                  date: DateTime.tryParse(
                                                          tripDate["date"] ?? "") ??
                                                      DateTime.now(),
                                                  crews: tripDate["crews"] ?? [],
                                                  userName: trip["name"] ?? "",
                                                  userPhone: user["phone"] ?? "",
                                                ),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            "Isi Feedback",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Image.asset("assets/camera.webp"),
                                ],
                              ),
                            ),

                    // TODO: Complete Payment Button
                    if (status.toLowerCase() != "paid" && status.toLowerCase() != "pending" && status.toLowerCase() != "expired" && status.toLowerCase() != "settled")
                      Column(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              // TODO: implement pembayaran
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text(
                                  "Selesaikan Pembayaran",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  CupertinoIcons.arrow_right_circle,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                    // TODO: Continue Payment Button
                    if (status.toLowerCase() == "pending")
                      Column(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () async {
                              final xenditUrl = booking["payment"]?["xenditInvoiceUrl"];
                              
                              if (xenditUrl != null && xenditUrl.toString().isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PaymentWebView(
                                      paymentUrl: xenditUrl.toString(),
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("URL pembayaran tidak tersedia"),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text(
                                  "Lanjutkan Pembayaran",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  CupertinoIcons.arrow_right_circle,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            // TODO: WhatsApp Button
            GestureDetector(
              onTap: _openWhatsApp,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366),
                  borderRadius: BorderRadius.circular(8),
                ),
                margin: const EdgeInsets.only(left: 16, right: 16, bottom: 40),
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: const [
                    Icon(FontAwesomeIcons.whatsapp, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      "Chat Admin",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case "paid":
        return "Berhasil";
      case "pending":
        return "Menunggu";
      case "expired":
        return "Expired";
      case "settled":
        return "Selesai";
      default:
        return "Gagal";
    }
  }

  String _formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return "-";
    try {
      final date = DateTime.parse(isoDate).toLocal();
      final formatter = DateFormat("d/MM/yyyy", "id_ID");
      return formatter.format(date);
    } catch (e) {
      return "-";
    }
  }

  String _mapPaymentMethod(dynamic methodId) {
    if (methodId == null) return "-";
    final normalized = methodId.toString().toUpperCase();
    return _paymentMethodTitles[normalized] ?? methodId.toString();
  }

  String _formatPaymentMethod(dynamic methodId) {
    if (methodId == null) return "-";
    return methodId.toString().replaceAll("_", " ");
  }
}
