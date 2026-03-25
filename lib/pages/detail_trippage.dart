import 'dart:async';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/helpers/smart_link.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/src/payment_webview.dart';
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
  int? _selectedRating;
  Map<int, bool> _participantExpandedState = {};
  Timer? _timer;
  Duration _remaining = Duration.zero;

  bool _isRincianExpanded = true;
  bool _isPesertaExpanded = true;
  bool _isInfoExpanded = true;
  bool _isShareExpanded = true;
  // bool _isGroupReadyExpanded = true;
  bool _isFeedbackExpanded = true;

  @override
  void initState() {
    super.initState();

    final participants = (widget.trip["bookingParticipants"] as List?) ?? [];
    for (int i = 0; i < participants.length; i++) {
      _participantExpandedState[i] = true;
    }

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
      debugPrint("Error calculating countdown");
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

  Future<void> _incrementShareCount(dynamic tripId) async {
    try {
      if (tripId == null) return;
      final id = int.tryParse(tripId.toString());
      if (id == null) return;

      await ApiService.post("/trips/$id/share");
    } catch (e) {
      debugPrint("Failed to increment share count");
    }
  }

  String _createShareableLink(Map<String, dynamic> trip) {
    final slug = trip["slug"]?.toString();
    final id = trip["id"]?.toString();

    if (slug != null && slug.isNotEmpty && slug != "null") {
      final deepLinkPath = "/trip/$slug";
      final shareableLink = SmartLink.createShareableLink(deepLinkPath);
      return shareableLink;
    } else if (id != null && id.isNotEmpty) {
      final deepLinkPath = "/trip/$id";
      final shareableLink = SmartLink.createShareableLink(deepLinkPath);
      return shareableLink;
    } else {
      return SmartLink.createShareableLink("/trip");
    }
  }

  Future<void> _shareTrip(Map<String, dynamic> trip) async {
    final box = context.findRenderObject();
    final shareableLink = _createShareableLink(trip);

    await Share.share(
      "Yuk cek trip ini dari Travel Buddies!\n${trip["title"] ?? "-"}\n\n$shareableLink",
      sharePositionOrigin:
          (box is RenderBox) ? box.localToGlobal(Offset.zero) & box.size : Rect.zero,
    );

    await _incrementShareCount(trip["id"]);
  }

  Future<void> _openWhatsApp() async {
    final booking = widget.trip;
    final Map<String, dynamic> trip =
        (booking["trip"] is Map<String, dynamic>) ? booking["trip"] : {};
    final Map<String, dynamic> tripDate =
        (booking["tripDate"] is Map<String, dynamic>) ? booking["tripDate"] : {};

    // Order ID
    final orderId = booking["orderId"]?.toString() ?? "-";

    // Nama Pemesan (first participant or booking owner)
    final participants = (booking["bookingParticipants"] as List?) ?? [];
    final firstParticipant = participants.isNotEmpty
        ? (participants[0]["participant"] ?? {})
        : {};
    final namaPemesan = firstParticipant["name"]?.toString() ?? "-";

    // Jumlah Peserta
    final slots = booking["slots"]?.toString() ?? "1";

    // Nama Trip
    final namaTrip = trip["title"]?.toString() ?? "-";

    // Tanggal Trip
    final tanggalTrip = Formatter.formatIndonesianDate(tripDate["date"]?.toString());

    // Status Pembayaran
    final paymentStatus = (booking["status"] ?? "").toString().toLowerCase();
    String statusPembayaran;
    switch (paymentStatus) {
      case "paid":
        statusPembayaran = "Lunas";
        break;
      case "pending":
        statusPembayaran = "Menunggu Pembayaran";
        break;
      case "expired":
        statusPembayaran = "Expired";
        break;
      default:
        statusPembayaran = booking["status"]?.toString() ?? "-";
    }

    // Metode Pembayaran
    final paymentMethodId = booking["payment"]?["method"];
    final paymentMethodLabel = _mapPaymentMethod(paymentMethodId);
    final paymentMethodName = _formatPaymentMethod(paymentMethodId);
    final metodePembayaran = paymentMethodLabel == "Virtual Account"
        ? "Bank $paymentMethodName"
        : paymentMethodName;

    // Total Harga
    int parseIntSafe(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final finalPrice = parseIntSafe(booking["amount"]);
    final totalHarga = Formatter.formatPrice(finalPrice);

    // Diskon/Promo
    final items = booking["items"] as List<dynamic>? ?? [];
    final List<String> discountLines = [];

    for (var item in items) {
      final map = Map<String, dynamic>.from(item as Map);
      final rawName = (map["name"]?.toString() ?? "").toLowerCase().trim();
      final name = rawName.split(RegExp(r"\s+")).first;
      final price = (map["price"] as num?)?.toInt() ?? 0;
      final quantity = (map["quantity"] as num?)?.toInt() ?? 1;

      if (name.contains("promo") || name.contains("diskon")) {
        final displayName = map["name"]
            .toString()
            .replaceFirst(RegExp(r'^Promo:\s*', caseSensitive: false), '');
        final amount = (price * quantity).abs();
        discountLines.add("${Formatter.formatPrice(amount)} - $displayName");
      } else if (name.contains("cashback")) {
        final displayName = map["name"]
            .toString()
            .replaceFirst(RegExp(r'^Cashback:\s*', caseSensitive: false), '');
        final amount = (price * quantity).abs();
        discountLines.add("${Formatter.formatPrice(amount)} - $displayName");
      } else if (name.contains("voucher")) {
        final displayName = map["name"]
            .toString()
            .replaceFirst(RegExp(r'^Voucher:\s*', caseSensitive: false), '');
        final amount = (price * quantity).abs();
        discountLines.add("${Formatter.formatPrice(amount)} - $displayName");
      }
    }

    final diskonPromo =
        discountLines.isNotEmpty ? discountLines.join(", ") : "-";

    // Status Keberangkatan
    final tripStatus = (tripDate["status"] ?? "").toString().toLowerCase();
    String statusKeberangkatan;
    switch (tripStatus) {
      case "pending":
        statusKeberangkatan = "Menunggu Kuota";
        break;
      case "depart":
        statusKeberangkatan = "Dikonfirmasi Berangkat";
        break;
      case "cancel":
        statusKeberangkatan = "Trip Batal";
        break;
      case "done":
        statusKeberangkatan = "Trip Selesai";
        break;
      default:
        statusKeberangkatan = tripStatus.isNotEmpty ? tripStatus : "-";
    }

    // Sisa Kuota
    final int quota = tripDate["quota"] ?? 17;
    final int booked = int.tryParse(tripDate["booked"]?.toString() ?? "0") ?? 0;
    final int sisaKuota = quota - booked;

    // Build message
    final message = '''
    Halo mindies aku mau tanya tentang :

Order ID : $orderId

==========================

Nama Pemesan : $namaPemesan
Jumlah Peserta : $slots
Nama Trip : $namaTrip
Tanggal Trip : $tanggalTrip
Status Pembayaran : $statusPembayaran
Metode Pembayaran : $metodePembayaran
Total Harga : $totalHarga
Diskon/Promo : $diskonPromo
Status Keberangkatan : $statusKeberangkatan
Sisa Kuota : $sisaKuota Peserta''';

    final encodedMessage = Uri.encodeComponent(message);
    final uri = Uri.parse("whatsapp://send?phone=6281382471642&text=$encodedMessage");

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      final fallbackUri = Uri.parse(
          "https://wa.me/6281382471642?text=$encodedMessage");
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
    final Map<String, dynamic> trip =
        (booking["trip"] is Map<String, dynamic>) ? booking["trip"] : {};
    final Map<String, dynamic> tripDate =
        (booking["tripDate"] is Map<String, dynamic>) ? booking["tripDate"] : {};
    final int booked = int.tryParse(tripDate["booked"].toString()) ?? 0;
    final int slots = int.tryParse(booking["slots"].toString()) ?? 1;
    final String status = booking["status"] ?? "";

    //* total for main trip (price * slots) - used for display
    final int tripPrice = booking["items"][0]["price"];
    final int totalTripPrice = tripPrice * slots;

    //* additionalOrder and additionalPrices are needed for display
    final additionalOrder = booking["additionalOrder"] as List<dynamic>? ?? [];
    final additionalPrices = (trip["destinations"] != null &&
            (trip["destinations"] as List).isNotEmpty)
        ? (trip["destinations"][0]["additional_prices"] as List<dynamic>? ?? [])
        : <dynamic>[];

    //* Extract unique number from items array
    final items = booking["items"] as List<dynamic>? ?? [];
    final uniqueNumberItem = items.firstWhere(
      (item) => item["name"]?.toString().toLowerCase() == "unique number",
      orElse: () => null,
    );

    //* Categorize items
    final List<Map<String, dynamic>> tripItems = [];
    final List<Map<String, dynamic>> additionalItems = [];
    final List<Map<String, dynamic>> promoDiscountItems = [];
    final List<Map<String, dynamic>> cashbackDiscountItems = [];
    final List<Map<String, dynamic>> voucherCashbackItems = [];

    for (var item in items) {
      final map = Map<String, dynamic>.from(item as Map);
      final id = (map["id"]?.toString() ?? "").toLowerCase();
      final rawName = (map["name"]?.toString() ?? "").toLowerCase();
      final name = rawName.trim().split(RegExp(r"\s+")).first.toLowerCase();
      final price = (map["price"] as num?)?.toInt() ?? 0;

      // Check id field first for discount categorization
      if (name.contains("cashback")) {
        // Cashback items (immediate discount - show as "Cashback Potongan")
        cashbackDiscountItems.add(map);
      } else if (name.contains("voucher")) {
        // Voucher items (future reward - show as "Cashback yang akan didapatkan" with yellow box)
        voucherCashbackItems.add(map);
      } else if (name.contains("promo")) {
        // Promo discount items
        promoDiscountItems.add(map);
      } else if (price < 0 || name.contains("diskon") || name.contains("voucher") || name.contains("promo")) {
        // Fallback: check name and price for discounts
        promoDiscountItems.add(map);
      } else if (id.contains("trip-") ||
                 name.contains("snorkeling di peucang") || 
                 name.contains("open trip") || 
                 name.contains("pulau") ||
                 items.indexOf(item) == 0) {
        tripItems.add(map);
      } else {
        additionalItems.add(map);
      }
    }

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

    final paymentStatus = (status).toString().toLowerCase();
    final tripStatus = (tripDate['status'] ?? '').toString().toLowerCase();
    final DateTime tripDateParsed = DateTime.parse(tripDate["date"]);
    final DateTime decisionDate = tripDateParsed.subtract(const Duration(days: 2));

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
          case "pending":
            headerBadgeText = "Menunggu Kuota";
            headerBadgeBgColor = const Color(0xFFFFF6BC);
            headerBadgeTextColor = const Color(0xFFB29B02);
            break;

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

          default:
            headerBadgeText = "Trip Selesai";
            headerBadgeBgColor = Colors.grey.shade200;
            headerBadgeTextColor = Colors.black;
        }
        break;

      default:
        headerBadgeText = "Trip Selesai";
        headerBadgeBgColor = Colors.grey.shade200;
        headerBadgeTextColor = Colors.black;
    }

    late String paymentStatusText;
    late Color paymentStatusColor;
    late Color paymentStatusBgColor;

    switch (paymentStatus) {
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
        paymentStatusText = "-";
        paymentStatusColor = Colors.black;
    }

    //* format waktu mm:ss
    String countdownText =
        "${_remaining.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_remaining.inSeconds.remainder(60).toString().padLeft(2, '0')}";

    //* Calculate progress (booked / total quota)
    final int quota = tripDate["quota"] ?? 17;
    final double progress = booked / quota;
    final bool isFull = booked >= quota;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        scrolledUnderElevation: 0,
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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  //* Hero Card with Image
                  Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //* Image with Status Badge
                        Stack(
                          children: [
                            // Background Image
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: (trip["image"] != null &&
                                    trip["image"].toString().isNotEmpty)
                                ? Image.network(
                                    trip["image"],
                                    width: double.infinity,
                                    height: 150,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        "assets/empty_image.webp",
                                        width: double.infinity,
                                        height: 150,
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  )
                                : Image.asset(
                                    "assets/empty_image.webp",
                                    width: double.infinity,
                                    height: 150,
                                    fit: BoxFit.cover,
                                  ),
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
                                    Colors.black.withOpacity(0.3),
                                    Colors.black.withOpacity(0.6),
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
                                        Text(
                                          headerBadgeText,
                                          style: TextStyle(
                                            color: headerBadgeTextColor,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),

                                        //* Countdown Bar (Pending status)
                                        if (paymentStatus == "pending") ...[
                                          const SizedBox(width: 6),
                                          Text(
                                            countdownText,
                                            style: TextStyle(
                                              color: headerBadgeTextColor,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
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
                                    trip["title"] ?? "",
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
                                          trip["location"] ?? "",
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

                        //* Trip Info
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //* Date and Participants
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Tanggal Trip",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _formatDisplayDate(trip["date"]),
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        "Peserta Trip",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "$booked/$quota",
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 12),
                              
                              //* Progress Bar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 8,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isFull ? const Color(0xFF34C759) : const Color(0xFFFE5E00),
                                  ),
                                ),
                              ),
                              
                              if (!isFull) ...[
                                const SizedBox(height: 8),
                                
                                //* Additional Participants Text
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                    children: [
                                      const TextSpan(text: "Trip ini membutuhkan "),
                                      TextSpan(
                                        text: "${quota - booked} peserta",
                                        style: const TextStyle(
                                          color: Color(0xFFFE5E00),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const TextSpan(text: " lagi!"),
                                    ],
                                  ),
                                ),
                              ],
                              
                              const SizedBox(height: 16),
                              
                              //* Payment Status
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
                                        status == "PAID"
                                            ? Icons.check_circle
                                            : status == "PENDING"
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
                                      status.toLowerCase() != "pending" && status.toLowerCase() != "paid"
                                          ? "Rp -"
                                          : Formatter.formatPrice(finalPrice),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: status.toLowerCase() != "pending" && status.toLowerCase() != "paid"
                                            ? const Color(0xFFFE5E00)
                                            : Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              //* Payment Method
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Metode Pembayaran",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        paymentMethodLabel == "Virtual Account"
                                            ? "Bank $paymentMethodName"
                                            : paymentMethodName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        paymentMethodLabel,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  //* Expandable Section: Bantu Kami Jadi Lebih Baik
                  if (tripStatus == "done")
                    _buildExpandableSection(
                      title: "Bantu Kami Jadi Lebih Baik",
                      isExpanded: _isFeedbackExpanded,
                      onTap: () => setState(
                        () => _isFeedbackExpanded = !_isFeedbackExpanded,
                      ),
                      child: _buildFeedbackContent(),
                    ),

                  //* Expandable Section: Grup Perjalanan Sudah Siap
                  // if (tripStatus == "depart" || tripStatus == "full")
                  //   _buildExpandableSection(
                  //     title: "Grup Perjalanan Sudah Siap! 🎊",
                  //     isExpanded: _isGroupReadyExpanded,
                  //     onTap: () =>
                  //         setState(() => _isGroupReadyExpanded = !_isGroupReadyExpanded),
                  //     child: Column(
                  //       children: [

                  //         // Participants Card
                  //         Container(
                  //           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                  //           decoration: BoxDecoration(
                  //             color: Colors.grey.shade100,
                  //             borderRadius: BorderRadius.circular(10),
                  //           ),
                  //           child: Row(
                  //             children: [
                  //               _buildAvatarStack(booked),
                  //               const SizedBox(width: 8),
                  //               Expanded(
                  //                 child: Column(
                  //                   crossAxisAlignment: CrossAxisAlignment.start,
                  //                   children: [
                  //                     Text(
                  //                       "$booked Peserta",
                  //                       style: const TextStyle(
                  //                         fontWeight: FontWeight.bold,
                  //                       ),
                  //                     ),
                  //                     const SizedBox(height: 4),
                  //                     const Text(
                  //                       "Siap untuk berangkat di trip ini",
                  //                       style: TextStyle(
                  //                         fontSize: 12,
                  //                         color: Colors.black54,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),

                  //         const SizedBox(height: 16),

                  //         // Tour Leader Card
                  //         Container(
                  //           padding: const EdgeInsets.all(16),
                  //           decoration: BoxDecoration(
                  //             color: Colors.white,
                  //             border: Border.all(color: Colors.grey.shade300),
                  //             borderRadius: BorderRadius.circular(10),
                  //           ),
                  //           child: Row(
                  //             children: [
                  //               Image.asset(
                  //                 "assets/icons/icon_tb.png",
                  //                 width: 50,
                  //                 height: 50,
                  //                 fit: BoxFit.cover,
                  //               ),
                  //               const SizedBox(width: 12),
                  //               Expanded(
                  //                 child: Column(
                  //                   crossAxisAlignment: CrossAxisAlignment.start,
                  //                   children: const [
                  //                     Text(
                  //                       "Tour Leader untuk trip ini",
                  //                       style: TextStyle(
                  //                         fontWeight: FontWeight.bold,
                  //                       ),
                  //                     ),
                  //                     SizedBox(height: 4),
                  //                     Text(
                  //                       "Travel Buddies Team",
                  //                       style: TextStyle(
                  //                         fontSize: 13,
                  //                         color: Colors.black54,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),

                  //* Expandable Section: Rincian Harga
                  _buildExpandableSection(
                    title: "Rincian Harga",
                    isExpanded: _isRincianExpanded,
                    onTap: () => setState(() => _isRincianExpanded = !_isRincianExpanded),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                                  Text(
                                    "${trip["title"] ?? "-"} (x$slots)",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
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
                        const SizedBox(height: 8),

                        if (additionalOrder.isEmpty)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Tidak ada harga additional",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                              const Text(
                                "Rp -",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          )
                        else
                          ...List.generate(additionalOrder.length, (index) {
                            final item = additionalOrder[index];
                            final name = item["name"]?.toString() ?? "-";
                            final quantity = (item["quantity"] as num?)?.toInt() ?? 1;
                            final additionalId = item["additionalId"];
                            final matching = additionalPrices.firstWhere(
                              (p) => p["additionalId"] == additionalId,
                              orElse: () => null,
                            );

                            final pPromo = parseIntSafe(matching?["promoPrice"]);
                            final pBase = parseIntSafe(matching?["price"]);
                            final unitPrice = (pPromo > 0) ? pPromo : pBase;
                            final totalAddOnsPrice = unitPrice * quantity;

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    quantity > 1 ? "$name (x$quantity)" : name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                Text(
                                  totalAddOnsPrice == 0 ? "Rp -" : Formatter.formatPrice(totalAddOnsPrice),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            );
                          }),

                        const SizedBox(height: 16),

                        //* Unique Number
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

                        const SizedBox(height: 16),

                        //* Discount Promo Section
                        if (promoDiscountItems.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Diskon Promo",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...promoDiscountItems.map((item) {
                                  final name = item["name"]?.toString() ?? "-";
                                  final price = (item["price"] as num?)?.toInt() ?? 0;
                                  final quantity = (item["quantity"] as num?)?.toInt() ?? 1;
                                  final lineTotal = (price * quantity).abs();

                                  // Extract promo name (remove "Promo: " prefix if present)
                                  final displayName = name.replaceFirst(RegExp(r'^Promo:\s*', caseSensitive: false), '');
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            quantity > 1 ? "$displayName untuk (x$quantity) Peserta" : displayName,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.green.shade700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          Formatter.formatPrice(lineTotal),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.green.shade800,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],

                        //* Diskon Voucher Section
                        if (voucherCashbackItems.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Cashback Potongan",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...voucherCashbackItems.map((item) {
                                  final name = item["name"]?.toString() ?? "-";
                                  final price = (item["price"] as num?)?.toInt() ?? 0;
                                  final quantity = (item["quantity"] as num?)?.toInt() ?? 1;
                                  final lineTotal = price * quantity;
                                  // Backend sends discount as negative; show as positive amount
                                  final displayAmount = lineTotal.abs();
                                  
                                  // Extract voucher name (remove "Voucher: " prefix if present)
                                  final displayName = name.replaceFirst(RegExp(r'^Voucher:\s*', caseSensitive: false), '');
                                  
                                  // Extract percentage if present in name (e.g., "10%")
                                  String displayText = displayName;
                                  final percentMatch = RegExp(r'(\d+)%').firstMatch(displayName);
                                  if (percentMatch != null) {
                                    percentMatch.group(1);
                                    displayText = displayName;
                                  }
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            quantity > 1 ? "$displayText untuk (x$quantity) Peserta" : displayText,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.green.shade700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          Formatter.formatPrice(displayAmount),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.green.shade800,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],

                        //* Diskon Cashback Section
                        if (cashbackDiscountItems.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Cashback yang akan didapatkan",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...cashbackDiscountItems.map((item) {
                                  final name = item["name"]?.toString() ?? "-";
                                  final price = (item["price"] as num?)?.toInt() ?? 0;
                                  final quantity = (item["quantity"] as num?)?.toInt() ?? 1;
                                  final lineTotal = price * quantity;
                                  // Backend sends voucher as negative (discount); show as positive "cashback akan didapatkan"
                                  final displayAmount = lineTotal.abs();
                                  
                                  // Extract cashback name (remove "Cashback: " prefix if present)
                                  final displayName = name.replaceFirst(RegExp(r'^Cashback:\s*', caseSensitive: false), '');
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            quantity > 1 ? "$displayName untuk (x$quantity) Peserta" : displayName,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.green.shade700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          Formatter.formatPrice(displayAmount),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.green.shade800,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          //* Yellow info box (only for voucher-xxx)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD604),
                              borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
                            ),
                            child: const Text(
                              "Penggunaan cashback hanya bisa digunakan untuk pembelian selanjutnya.",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        //* Total
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total Harga",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              Formatter.formatPrice(finalPrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  //* Expandable Section: Peserta dalam Pesanan Ini
                  _buildExpandableSection(
                    title: "Peserta Dalam Pesanan Ini",
                    isExpanded: _isPesertaExpanded,
                    onTap: () => setState(() => _isPesertaExpanded = !_isPesertaExpanded),
                    child: Column(
                      children: [
                        ...List.generate(participants.length, (index) {
                          final p = participants[index];

                          return _buildParticipantCard(
                            index: index,
                            name: p["name"] ?? "-",
                            email: p["email"] ?? "-",
                            phone: p["phone"] ?? "-",
                            meetingPoint: p["meetingPoint"] ?? "-",
                          );
                        }),

                        const Text(
                          "Pastikan data sudah sesuai ya! ✨",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (paymentStatus != "expired" && tripStatus != "depart" && tripStatus != "done")
                    //* Expandable Section: Informasi Trip
                    _buildExpandableSection(
                      title: "Informasi Trip",
                      isExpanded: _isInfoExpanded,
                      onTap: () => setState(() => _isInfoExpanded = !_isInfoExpanded),
                      child: Column(
                        children: [
                          _buildInfoItem(
                            icon: Icons.info_outline,
                            iconColor: Colors.blue,
                            iconBgColor: Colors.blue.shade50,
                            title: "Pemberitahuan Keputusan Trip",
                            description: Text.rich(
                              TextSpan(
                                text: "Kami akan menginformasikan keputusan trip ini di tanggal ",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: Formatter.formatDateOfBirth(decisionDate),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoItem(
                            icon: Icons.check_circle_outline,
                            iconColor: Colors.green,
                            iconBgColor: Colors.green.shade50,
                            title: "Garansi Refund",
                            description: Text(
                              "Tenang! Kalau kuota trip tidak terpenuhi, 100% uang kamu akan kami refund sepenuhnya maksimal dalam H+3 hari kerja dari pengajuan refund.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  //* Expandable Section: Bantu agar trip ini berjalan
                  if (paymentStatus != "expired" && tripStatus != "depart" && tripStatus != "done" && tripStatus != "cancel")
                    _buildExpandableSection(
                      title: "Bantu Agar Trip Ini Berjalan",
                      isExpanded: _isShareExpanded,
                      onTap: () => setState(() => _isShareExpanded = !_isShareExpanded),
                      child: Column(
                        children: [
                          Text(
                            "Yuk, bantu share ke teman-teman kamu supaya kuota trip cepat terpenuhi.",
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFFE5E00),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                _shareTrip(trip);
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    "Bagikan Trip Ini",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.share, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: status.toLowerCase() == "pending" ? 190 : 140),
                ],
              ),
            ),
          ),
        ],
      ),

      //* Bottom Buttons
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //* Continue Payment Button (Pending)
            if (status.toLowerCase() == "pending")
              SizedBox(
                width: double.infinity,
                height: 53,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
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
                  child: const Text(
                    "Lanjutkan Pembayaran",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            //* WhatsApp Button
            GestureDetector(
              onTap: _openWhatsApp,
              child: Container(
                margin: const EdgeInsets.only(bottom: 50),
                padding: EdgeInsets.all(16),
                width: double.infinity,
                height: 53,
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: const [
                    Icon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Hubungi Admin",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildExpandableSection({
    required String title,
    required bool isExpanded,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: child,
            ),
        ],
      ),
    );
  }

  // Widget _buildAvatarStack(int total) {
  //   final displayCount = total >= 1 ? 5 : total;

  //   return SizedBox(
  //     width: 133,
  //     height: 45,
  //     child: Stack(
  //       children: List.generate(displayCount, (index) {
  //         return Positioned(
  //           left: index * 22,
  //           child: Container(
  //             width: 45,
  //             height: 45,
  //             decoration: BoxDecoration(
  //               color: Color(0xFFD7EDFF),
  //               shape: BoxShape.circle,
  //               border: Border.all(color: Colors.white, width: 3),
  //             ),
  //             child: const Icon(
  //               Icons.person,
  //               size: 25,
  //               color: Color(0xFF1B75BC),
  //             ),
  //           ),
  //         );
  //       }),
  //     ),
  //   );
  // }

  Widget _buildFeedbackContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Gimana pengalaman kamu trip bersama travel buddies?",
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (index) {
            return _buildEmojiItem(index);
          }),
        ),
      ],
    );
  }

  Widget _buildEmojiItem(int index) {
    final isSelected = _selectedRating == index;

    final List<IconData> icons = [
      Icons.sentiment_very_dissatisfied,
      Icons.sentiment_dissatisfied,
      Icons.sentiment_neutral,
      Icons.sentiment_satisfied,
      Icons.sentiment_very_satisfied,
    ];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRating = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFFF7CE)
              : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: const Color(0xFFFFD604), width: 2)
              : null,
        ),
        child: Icon(
          icons[index],
          size: 30,
          color: isSelected
              ? const Color(0xFF25A6DD)
              : Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _buildParticipantCard({
    required int index,
    required String name,
    required String email,
    required String phone,
    required String meetingPoint,
  }) {
    final bool isExpanded = _participantExpandedState[index] ?? true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _participantExpandedState[index] = !isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9EFF6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Color(0XFF1B75BC),
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey.shade600,
                  )
                ],
              ),
            ),
          ),

          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  _buildInfoRow(Icons.email_outlined, email),
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.phone_outlined, phone),
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.location_on_outlined, meetingPoint),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required Widget description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(8),
            shape: BoxShape.rectangle,
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              description
            ],
          ),
        ),
      ],
    );
  }

  String _formatDisplayDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return "-";
    try {
      final date = DateTime.parse(isoDate).toLocal();
      final formatter = DateFormat("MMMM dd, yyyy", "id_ID");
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
