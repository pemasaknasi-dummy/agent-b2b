// ignore_for_file: prefer_final_fields, unused_field

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/helpers/smart_link.dart';
import 'package:travel_buddies_apps/pages/feedback.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/src/payment_webview.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travel_buddies_apps/pages/private_add_participant.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/order_summary.dart';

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

  const DetailTripPage({super.key, required this.trip, this.showBack = true});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<DetailTripPage> createState() => _DetailTripPageState();
}

class _DetailTripPageState extends State<DetailTripPage> {
  Map<String, dynamic>? _bookingData;
  bool _isRefreshing = false;
  int? _selectedRating;
  Map<int, bool> _participantExpandedState = {};
  Timer? _timer;
  Duration _remaining = Duration.zero;
  List<String> _documentationLinks = [];

  bool _isLoadingDocs = false;
  bool _isRincianExpanded = true;
  bool _isPaymentExpanded = true;
  bool _isPesertaExpanded = true;
  bool _isInfoExpanded = true;
  bool _isShareExpanded = true;
  // bool _isGroupReadyExpanded = true;
  bool _isFeedbackExpanded = true;
  bool _isTripItem(String itemName, String? tripTitle) {
    if (tripTitle == null || tripTitle.isEmpty) return false;
    return itemName.toLowerCase().startsWith(tripTitle.toLowerCase());
  }

  @override
  void initState() {
    super.initState();

    final participants = (widget.trip["bookingParticipants"] as List?) ?? [];
    for (int i = 0; i < participants.length; i++) {
      _participantExpandedState[i] = true;
    }

    // Todo: bisa ganti dengan waktu expired dari API
    if (widget.trip["status"]?.toLowerCase() == "pending") {
      _startCountdown();
    }

    final booking = widget.trip;
    if (booking["hasFeedback"] == true || booking["hasDocumentation"] == true) {
      _fetchDocumentationLinks();
    }

    //* Initialize selected rating from existing feedback data
    if (booking["hasFeedback"] == true) {
      final avgIdx = _getAverageFeedbackIndex(booking);
      if (avgIdx >= 0) {
        _selectedRating = avgIdx;
      }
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

  Future<void> _refreshBooking() async {
    final raw = _bookingData ?? widget.trip;
    final bookingId =
        (raw["id"] as num?)?.toInt() ?? (raw["bookingId"] as num?)?.toInt();
    if (bookingId == null) return;
    setState(() => _isRefreshing = true);
    try {
      final fresh = await ApiService.getBookingById(bookingId);
      if (fresh != null && mounted) {
        setState(() {
          _bookingData = fresh;
        });
      }
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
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

  Future<void> _fetchDocumentationLinks() async {
    final booking = widget.trip;
    final bookingId =
        (booking["id"] as num?)?.toInt() ??
        (booking["bookingId"] as num?)?.toInt();
    if (bookingId == null) return;

    setState(() => _isLoadingDocs = true);

    final data = await ApiService.fetchDocumentationLinks(bookingId);

    if (mounted) {
      setState(() {
        final raw = data?["documentationLink"];
        _documentationLinks = raw is List
            ? List<String>.from(raw.map((e) => e.toString()))
            : [];
        _isLoadingDocs = false;
      });
    }
  }

  int _getAverageFeedbackIndex(Map<String, dynamic> booking) {
    final feedback = booking["feedback"];
    if (feedback == null) return -1;

    final scores = [
      (feedback["tourLeaderRating"] as num?)?.toInt() ?? 0,
      (feedback["tourLeaderServiceRating"] as num?)?.toInt() ?? 0,
      (feedback["facilityRating"] as num?)?.toInt() ?? 0,
      (feedback["itineraryRating"] as num?)?.toInt() ?? 0,
      (feedback["documentationRating"] as num?)?.toInt() ?? 0,
    ].where((s) => s > 0).toList();

    if (scores.isEmpty) return -1;
    final avg = scores.reduce((a, b) => a + b) / scores.length;
    return (avg.round() - 1).clamp(0, 4); // convert to 0-based index
  }

  Future<void> _shareTrip(Map<String, dynamic> trip) async {
    final box = context.findRenderObject();
    final shareableLink = _createShareableLink(trip);

    await Share.share(
      "Yuk cek trip ini dari Travel Buddies!\n${trip["title"] ?? "-"}\n\n$shareableLink",
      sharePositionOrigin: (box is RenderBox)
          ? box.localToGlobal(Offset.zero) & box.size
          : Rect.zero,
    );

    await _incrementShareCount(trip["id"]);
  }

  Future<void> _openWhatsApp() async {
    final booking = widget.trip;
    final Map<String, dynamic> trip = (booking["trip"] is Map<String, dynamic>)
        ? booking["trip"]
        : {};
    final Map<String, dynamic> tripDate =
        (booking["tripDate"] is Map<String, dynamic>)
        ? booking["tripDate"]
        : {};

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
    final tanggalTrip = Formatter.formatIndonesianDate(
      tripDate["date"]?.toString(),
    );

    // Status Pembayaran
    final paymentStatus =
        ((booking["payment"]?["status"]) ?? booking["status"] ?? "")
            .toString()
            .toLowerCase();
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
    final paymentDetails = booking["payment"]?["details"];
    final firstDetail = (paymentDetails is List && paymentDetails.isNotEmpty)
        ? paymentDetails[0]
        : null;
    final paymentMethodId =
        firstDetail?["method"] ?? booking["payment"]?["method"];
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

    final finalPrice = parseIntSafe(
      booking["payment"]?["totalAmount"] ?? booking["amount"],
    );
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
        final displayName = map["name"].toString().replaceFirst(
          RegExp(r'^Promo:\s*', caseSensitive: false),
          '',
        );
        final amount = (price * quantity).abs();
        discountLines.add("${Formatter.formatPrice(amount)} - $displayName");
      } else if (name.contains("cashback")) {
        final displayName = map["name"].toString().replaceFirst(
          RegExp(r'^Cashback:\s*', caseSensitive: false),
          '',
        );
        final amount = (price * quantity).abs();
        discountLines.add("${Formatter.formatPrice(amount)} - $displayName");
      } else if (name.contains("voucher")) {
        final displayName = map["name"].toString().replaceFirst(
          RegExp(r'^Voucher:\s*', caseSensitive: false),
          '',
        );
        final amount = (price * quantity).abs();
        discountLines.add("${Formatter.formatPrice(amount)} - $displayName");
      }
    }

    final diskonPromo = discountLines.isNotEmpty
        ? discountLines.join(", ")
        : "-";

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

    // Build message
    final message =
        '''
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
Status Keberangkatan : $statusKeberangkatan''';

    final encodedMessage = Uri.encodeComponent(message);
    final uri = Uri.parse(
      "whatsapp://send?phone=6281382471642&text=$encodedMessage",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      final fallbackUri = Uri.parse(
        "https://wa.me/6281382471642?text=$encodedMessage",
      );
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

    final booking = _bookingData ?? widget.trip;
    final paymentDetailsList = List<dynamic>.from(
      booking["payment"]?["details"] as List<dynamic>? ?? [],
    );

    // Sort so 'pending' is at the end (makes it the highest 'Status Pembayaran' and at the top)
    paymentDetailsList.sort((a, b) {
      final statusA = a["status"]?.toString().toLowerCase() ?? "";
      final statusB = b["status"]?.toString().toLowerCase() ?? "";
      if (statusA == "pending" && statusB != "pending") return 1;
      if (statusA != "pending" && statusB == "pending") return -1;

      final dateA =
          DateTime.tryParse(a["createdAt"]?.toString() ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final dateB =
          DateTime.tryParse(b["createdAt"]?.toString() ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return dateA.compareTo(dateB);
    });

    int activePaymentIndex = -1;
    if (paymentDetailsList.isNotEmpty) {
      activePaymentIndex = paymentDetailsList.length - 1;
    }

    final activePaymentDetail = activePaymentIndex >= 0
        ? paymentDetailsList[activePaymentIndex]
        : null;
    final paymentMethodId =
        activePaymentDetail?["method"] ?? booking["payment"]?["method"];
    final paymentMethodLabel = _mapPaymentMethod(paymentMethodId);
    final paymentMethodName = _formatPaymentMethod(paymentMethodId);
    final Map<String, dynamic> trip = (booking["trip"] is Map<String, dynamic>)
        ? booking["trip"]
        : {};

    //* Extract meeting points from destinations (for Add Participant form)
    final List<Map<String, dynamic>> meetingPoints = () {
      final destinations = trip["destinations"];
      if (destinations is List && destinations.isNotEmpty) {
        final destMps = destinations[0]["destinationMeetingPoints"];
        if (destMps is List) {
          return destMps.map<Map<String, dynamic>>((mp) {
            final mpObj = mp["meetingPoint"] ?? mp;
            return {
              "id": mpObj["id"] ?? mp["meetingPointId"] ?? mp["id"],
              "location": mpObj["location"]?.toString() ?? "",
              "time": mp["time"]?.toString() ?? "",
            };
          }).toList();
        }
      }
      return <Map<String, dynamic>>[];
    }();
    final Map<String, dynamic> tripDate =
        (booking["tripDate"] is Map<String, dynamic>)
        ? booking["tripDate"]
        : {};

    final participants =
        (booking["bookingParticipants"] as List?)?.map<Map<String, dynamic>>((
          bp,
        ) {
          final participant = bp["participant"] ?? {};
          Map<String, dynamic> meeting = {};
          if (bp["meetingPoints"] != null && bp["meetingPoints"] is Map) {
            meeting = Map<String, dynamic>.from(bp["meetingPoints"]);
          }

          // Fallback to extract meeting point ID from label (e.g. "participant|MP:21")
          if (meeting.isEmpty && bp["label"] != null) {
            final label = bp["label"].toString();
            if (label.contains("MP:")) {
              final mpParts = label.split("MP:");
              if (mpParts.length > 1) {
                final mpIdStr = mpParts[1].split("|").first;
                final mpId = int.tryParse(mpIdStr);
                if (mpId != null) {
                  final foundMp = meetingPoints.firstWhere(
                    (m) => m["id"].toString() == mpId.toString(),
                    orElse: () => <String, dynamic>{},
                  );
                  if (foundMp.isNotEmpty) {
                    meeting = foundMp;
                  }
                }
              }
            }
          }

          return {
            "name": participant["name"],
            "email": participant["email"],
            "phone": participant["phone"],
            "meetingPoint": meeting["location"],
            "meetingTime": meeting["time"],
            "customerType": bp["customerType"],
          };
        }).toList() ??
        [];

    //* Private Trip = isGuarantee true in tripDate (from API response)
    final bool isPrivateTrip = tripDate["isGuarantee"] == true;
    final String status =
        ((booking["payment"]?["status"]) ?? booking["status"] ?? "").toString();

    //* Slots: hitung hanya participant yang bukan EXPIRED
    final allParticipants =
        (booking["bookingParticipants"] as List<dynamic>?) ?? [];
    final int paidParticipantCount = allParticipants
        .where(
          (bp) => (bp["status"] ?? "").toString().toUpperCase() != "EXPIRED",
        )
        .length;
    final int slots = paidParticipantCount > 0
        ? paidParticipantCount
        : (int.tryParse(booking["slots"].toString()) ?? 1);

    //* items array
    final items = booking["items"] as List<dynamic>? ?? [];

    //* Only PAID items (exclude EXPIRED)
    final paidItems = items
        .where(
          (item) =>
              (item["status"] ?? "").toString().toUpperCase() != "EXPIRED",
        )
        .toList();

    //* total for main trip (price * slots) - used for display
    final int tripPrice = parseIntSafe(trip["promoPrice"] ?? trip["price"]);
    final int totalTripPrice = tripPrice * slots;

    //* additionalOrder and additionalPrices are needed for display
    final additionalOrder = booking["additionalOrder"] as List<dynamic>? ?? [];
    final additionalPrices =
        (trip["destinations"] != null &&
            (trip["destinations"] as List).isNotEmpty)
        ? (trip["destinations"][0]["additional_prices"] as List<dynamic>? ?? [])
        : <dynamic>[];

    //* Build PAID quantity map per additionalId from items (exact name match)
    //* So the display shows quantity from PAID items only (exclude EXPIRED)
    final Map<dynamic, int> paidAdditionalQty = {};
    for (final item in paidItems) {
      final itemName = (item["name"]?.toString() ?? "").toLowerCase().trim();
      if (itemName == "unique number" || itemName.startsWith("add participant"))
        continue;
      // Exact name match against additionalOrder to avoid trip item collision
      // Also match items with " (+...)" suffix for additional participants' add-ons
      for (final ao in additionalOrder) {
        final aoName = (ao["name"]?.toString() ?? "").toLowerCase().trim();
        if (itemName == aoName || itemName.startsWith('$aoName (')) {
          final qty = (item["quantity"] as num?)?.toInt() ?? 0;
          final id = ao["additionalId"];
          paidAdditionalQty[id] = (paidAdditionalQty[id] ?? 0) + qty;
        }
      }
    }

    //* Extract unique number from PAID items only
    final uniqueNumberItem = paidItems.firstWhere(
      (item) => item["name"]?.toString().toLowerCase() == "unique number",
      orElse: () => null,
    );

    //* Categorize items
    final List<Map<String, dynamic>> tripItems = [];
    final List<Map<String, dynamic>> additionalItems = [];
    final List<Map<String, dynamic>> promoDiscountItems = [];
    final List<Map<String, dynamic>> cashbackDiscountItems = [];
    final List<Map<String, dynamic>> voucherCashbackItems = [];

    for (var i = 0; i < paidItems.length; i++) {
      final map = Map<String, dynamic>.from(paidItems[i] as Map);
      final rawName = (map["name"]?.toString() ?? "").trim();
      final nameLower = rawName.toLowerCase();
      final price = (map["price"] as num?)?.toInt() ?? 0;

      if (nameLower == "unique number") {
        // handled separately via uniqueNumberItem
        continue;
      } else if (nameLower.startsWith("cashback")) {
        cashbackDiscountItems.add(map);
      } else if (nameLower.startsWith("voucher")) {
        voucherCashbackItems.add(map);
      } else if (nameLower.startsWith("promo") ||
          price < 0 ||
          nameLower.contains("diskon")) {
        promoDiscountItems.add(map);
      } else if (i == 0 ||
          RegExp(
            r'\((?:ADULT|CHILD|FOREIGN|FOREIGNCHILD)\)',
            caseSensitive: false,
          ).hasMatch(rawName) ||
          _isTripItem(rawName, trip["title"]?.toString()) ||
          nameLower.startsWith("add participant") ||
          nameLower.startsWith("penambahan peserta")) {
        // First item is always base trip; subsequent items matching trip title
        // pattern (with or without customerType suffix) are also trip items
        tripItems.add(map);
      } else {
        additionalItems.add(map);
      }
    }

    //* Calculate total add-ons price to use it in UI globally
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

    int totalAddOnsPriceFromItems = 0;
    for (final detail in paymentDetailsList) {
      final rawResponse = detail["rawResponse"];
      if (rawResponse is Map<String, dynamic>) {
        final items = rawResponse["items"] as List<dynamic>? ?? [];
        for (final item in items) {
          final name = item["name"]?.toString() ?? "";
          if (name.toLowerCase().contains("(additional)")) {
            final price = parseIntSafe(item["price"]);
            final qty = parseIntSafe(item["quantity"]);
            totalAddOnsPriceFromItems += price * (qty > 0 ? qty : 1);
          }
        }
      }
    }

    totalAddOnsPrice += totalAddOnsPriceFromItems;

    //* finalPrice = sum of PAID payment grossAmount only (exclude EXPIRED)
    int finalPrice;
    final paidPaymentDetails = paymentDetailsList
        .where((d) => (d["status"] ?? "").toString().toUpperCase() == "PAID")
        .toList();
    if (paidPaymentDetails.isNotEmpty) {
      finalPrice = paidPaymentDetails.fold<int>(
        0,
        (sum, d) =>
            sum +
            (parseIntSafe(d["grossAmount"]) > 0
                ? parseIntSafe(d["grossAmount"])
                : parseIntSafe(d["amount"]) > 0
                ? parseIntSafe(d["amount"])
                : parseIntSafe(d["totalAmount"])),
      );
    } else if (booking["amount"] != null) {
      //* Use total price from backend API
      finalPrice = parseIntSafe(booking["amount"]);
    } else {
      //* Fallback: calculate manually if amount is not provided
      //* final total (int)
      finalPrice = totalTripPrice + totalAddOnsPrice;
    }

    final paymentStatus = (status).toString().toLowerCase();
    final tripStatus = (tripDate['status'] ?? '').toString().toLowerCase();
    final DateTime tripDateParsed = DateTime.parse(tripDate["date"]);
    final DateTime decisionDate = tripDateParsed.subtract(
      const Duration(days: 2),
    );

    //* Calculate feedback availability time (H-6 jam dari 00:00 WIB)
    final int tripDays = (trip["days"] as num?)?.toInt() ?? 1;
    final DateTime lastTripDay = DateTime(
      tripDateParsed.year,
      tripDateParsed.month,
      tripDateParsed.day + (tripDays - 2),
      18,
      0,
      0, // 18:00 WIB (6 jam sebelum 00:00)
    );
    final DateTime now = DateTime.now();
    final bool isTripDone = tripStatus == "done";
    final bool isTripDepart = tripStatus == "depart";
    final bool isWithinFeedbackTime = now.isAfter(lastTripDay);
    final bool canShowFeedback =
        paymentStatus == "paid" &&
        (isTripDone || (isTripDepart && isWithinFeedbackTime));

    // late String headerBadgeText;
    // late Color headerBadgeBgColor;
    // late Color headerBadgeTextColor;

    // switch (paymentStatus) {
    //   case "expired":
    //     headerBadgeText = "Waktu Habis";
    //     headerBadgeBgColor = const Color(0xFFFFD3CE);
    //     headerBadgeTextColor = Colors.red;
    //     break;

    //   case "pending":
    //     headerBadgeText = "Menunggu Pembayaran";
    //     headerBadgeBgColor = const Color(0xFFBCECFF);
    //     headerBadgeTextColor = Colors.blue;
    //     break;

    //   case "paid":
    //     switch (tripStatus) {
    //       case "depart":
    //       case "full":
    //         headerBadgeText = "Trip Dikonfirmasi Berangkat";
    //         headerBadgeBgColor = const Color(0xFFDAFFDC);
    //         headerBadgeTextColor = Colors.green;
    //         break;

    //       case "cancel":
    //         headerBadgeText = "Trip Batal";
    //         headerBadgeBgColor = const Color(0xFFFF383C);
    //         headerBadgeTextColor = Colors.white;
    //         break;

    //       case "done":
    //         headerBadgeText = "Trip Selesai";
    //         headerBadgeBgColor = Colors.grey.shade200;
    //         headerBadgeTextColor = Colors.black;
    //         break;

    //       default:
    //         headerBadgeText = "";
    //         headerBadgeBgColor = Colors.transparent;
    //         headerBadgeTextColor = Colors.transparent;
    //     }
    //     break;

    //   default:
    //     headerBadgeText = "";
    //     headerBadgeBgColor = Colors.transparent;
    //     headerBadgeTextColor = Colors.transparent;
    // }

    // late String paymentStatusText;
    // late Color paymentStatusColor;
    // late Color paymentStatusBgColor;

    // Gunakan status dari active payment detail, bukan overall booking status
    final activeDetailStatus =
        (activePaymentDetail?["status"]?.toString() ?? status).toLowerCase();

    // switch (activeDetailStatus) {
    //   case "expired":
    //     paymentStatusText = "Expired";
    //     paymentStatusColor = const Color(0xFFFE5E00);
    //     paymentStatusBgColor = const Color(0xFFFFE6D7);
    //     break;

    //   case "pending":
    //     paymentStatusText = "Menunggu Pembayaran";
    //     paymentStatusColor = Colors.blue;
    //     paymentStatusBgColor = Colors.blue.shade50;
    //     break;

    //   case "paid":
    //     paymentStatusText = "Lunas";
    //     paymentStatusColor = Colors.green;
    //     paymentStatusBgColor = Colors.green.shade50;
    //     break;

    //   default:
    //     paymentStatusText = "-";
    //     paymentStatusColor = Colors.black;
    //     paymentStatusBgColor = Colors.grey.shade200;
    // }

    //* format waktu mm:ss
    String countdownText =
        "${_remaining.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_remaining.inSeconds.remainder(60).toString().padLeft(2, '0')}";

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Detail Pesanan",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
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
                  if (paymentStatus == "pending" && _remaining.inSeconds > 0)
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        border: Border.all(color: Colors.orange.shade200),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.timer_outlined,
                              color: Colors.orange.shade800,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  booking["paymentScheme"]
                                              ?.toString()
                                              .toUpperCase() ==
                                          "DP"
                                      ? "Selesaikan Pembayaran DP"
                                      : "Selesaikan Pembayaran",
                                  style: TextStyle(
                                    color: Colors.orange.shade900,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Batas waktu pembayaran Anda akan berakhir dalam:",
                                  style: TextStyle(
                                    color: Colors.orange.shade900,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade800,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    countdownText,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  //* Hero Card
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child:
                              (trip["image"] != null &&
                                  trip["image"].toString().isNotEmpty)
                              ? Image.network(
                                  trip["image"],
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Image.asset(
                                      "assets/empty_image.webp",
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    );
                                  },
                                )
                              : Image.asset(
                                  "assets/empty_image.webp",
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip["title"] ?? "",
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: Colors.black87,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      trip["location"] ?? "",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time_outlined,
                                    color: Colors.black87,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      Formatter.formatIndonesianDate(
                                        trip["date"],
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 1,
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

                  //* Expandable Section: Rincian Pembayaran
                  _buildExpandableSection(
                    title: "Rincian Pembayaran",
                    isExpanded: _isPaymentExpanded,
                    onTap: () => setState(
                      () => _isPaymentExpanded = !_isPaymentExpanded,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //* Metode Pembayaran
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Metode Pembayaran",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      paymentMethodLabel == "Virtual Account"
                                          ? "Bank $paymentMethodName"
                                          : paymentMethodName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  paymentMethodLabel,
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        //* Harga Breakdown
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Total Harga Trip ($slots Pax)",
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              Formatter.formatPrice(totalTripPrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),

                        //* Check if partial (Down Payment) or Full Payment
                        Builder(
                          builder: (context) {
                            final bool isDpScheme =
                                booking["paymentScheme"]
                                    ?.toString()
                                    .toUpperCase() ==
                                "DP";
                            final bool isPending = paymentStatus == "pending";
                            final bool isDpPending =
                                isDpScheme &&
                                isPending &&
                                booking["dpPaid"] != true;
                            final bool isDpPaid =
                                paymentStatus == "partial" ||
                                paymentStatus == "partial_paid" ||
                                (isDpScheme && booking["dpPaid"] == true);

                            if (isDpPending) {
                              // === 1. DP Belum Dibayar ===
                              final details =
                                  booking["payment"]?["details"]
                                      as List<dynamic>? ??
                                  [];
                              final dpDetail = details.firstWhere(
                                (d) => (d["orderId"] ?? "")
                                    .toString()
                                    .toUpperCase()
                                    .contains("-DP"),
                                orElse: () => details.firstWhere(
                                  (d) =>
                                      (d["status"] ?? "")
                                          .toString()
                                          .toUpperCase() ==
                                      "EXPIRED",
                                  orElse: () => null,
                                ),
                              );

                              int dpGrossAmount = 0;
                              int dpUnique = 0;
                              if (dpDetail != null) {
                                dpGrossAmount = parseIntSafe(
                                  dpDetail["grossAmount"],
                                );
                                if (dpGrossAmount == 0)
                                  dpGrossAmount = parseIntSafe(
                                    dpDetail["amount"],
                                  );

                                final allItems =
                                    booking["items"] as List<dynamic>? ?? [];
                                final uniqueItem = allItems.firstWhere(
                                  (item) =>
                                      item["name"]?.toString().toLowerCase() ==
                                          "unique number" &&
                                      item["paymentId"] == dpDetail["id"],
                                  orElse: () => null,
                                );
                                if (uniqueItem != null) {
                                  dpUnique = parseIntSafe(uniqueItem["price"]);
                                }
                              } else {
                                dpGrossAmount = finalPrice;
                              }

                              final int dpBaseAmount = dpGrossAmount - dpUnique;
                              final int totalTagihan = parseIntSafe(
                                booking["payment"]?["totalAmount"] ??
                                    booking["amount"],
                              );
                              final int sisaPelunasan =
                                  totalTagihan - dpGrossAmount;

                              return Column(
                                children: [
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            "Sisa Pelunasan",
                                            style: TextStyle(
                                              color: Colors.black54,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            "Dibayar maksimal H-7",
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "- ${Formatter.formatPrice(sisaPelunasan)}",
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: List.generate(
                                        50,
                                        (i) => Expanded(
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 2,
                                            ),
                                            height: 1,
                                            color: i.isEven
                                                ? Colors.black26
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        "Down Payment (DP)",
                                        style: TextStyle(
                                          color: Colors.black87,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        Formatter.formatPrice(dpBaseAmount),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (dpUnique > 0) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "Nomor Unik",
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          "+ ${Formatter.formatPrice(dpUnique)}",
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Divider(
                                      color: Colors.black12,
                                      thickness: 1,
                                      height: 1,
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            "Total Pembayaran",
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "Pembayaran DP Saat Ini",
                                            style: TextStyle(
                                              color: Colors.orange.shade800,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        Formatter.formatPrice(dpGrossAmount),
                                        style: TextStyle(
                                          color: Colors.orange.shade800,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            } else if (isDpPaid) {
                              // === 2. DP Sudah Dibayar (Sisa Pelunasan) ===
                              int remainingAmount = parseIntSafe(
                                booking["payment"]?["remainingAmount"],
                              );
                              if (remainingAmount <= 0) {
                                int totalTagihan = parseIntSafe(
                                  booking["payment"]?["totalAmount"] ??
                                      booking["amount"],
                                );
                                remainingAmount = totalTagihan - finalPrice;
                              }

                              final details =
                                  booking["payment"]?["details"]
                                      as List<dynamic>? ??
                                  [];
                              final pelunasanDetail = details.firstWhere(
                                (d) =>
                                    (d["status"] ?? "")
                                        .toString()
                                        .toUpperCase() ==
                                    "PENDING",
                                orElse: () => null,
                              );
                              int pelunasanUnique = 0;
                              if (pelunasanDetail != null) {
                                final allItems =
                                    booking["items"] as List<dynamic>? ?? [];
                                final uniqueItem = allItems.firstWhere(
                                  (item) =>
                                      item["name"]?.toString().toLowerCase() ==
                                          "unique number" &&
                                      item["paymentId"] ==
                                          pelunasanDetail["id"],
                                  orElse: () => null,
                                );
                                if (uniqueItem != null) {
                                  pelunasanUnique = parseIntSafe(
                                    uniqueItem["price"],
                                  );
                                }
                              }

                              return Column(
                                children: [
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        "Down Payment (DP)",
                                        style: TextStyle(
                                          color: Colors.black54,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_outline,
                                            color: Colors.green,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            "Lunas",
                                            style: const TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  if (activeDetailStatus != "paid") ...[
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: List.generate(
                                          50,
                                          (i) => Expanded(
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 2,
                                                  ),
                                              height: 1,
                                              color: i.isEven
                                                  ? Colors.black26
                                                  : Colors.transparent,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],

                                  if (activeDetailStatus == "paid") ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "Pelunasan Trip Sisa Pokok",
                                          style: TextStyle(
                                            color: Colors.black54,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Row(
                                          children: const [
                                            Icon(
                                              Icons.check_circle_outline,
                                              color: Colors.green,
                                              size: 14,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              "Lunas",
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Divider(
                                        color: Colors.black12,
                                        thickness: 1,
                                        height: 1,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        const Text(
                                          "Status Pembayaran",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade50,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Text(
                                            "TELAH LUNAS SEMUA",
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ] else ...[
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "Sisa Pelunasan",
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          Formatter.formatPrice(
                                            remainingAmount - pelunasanUnique,
                                          ),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (pelunasanUnique > 0) ...[
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            "Nomor Unik",
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "+ ${Formatter.formatPrice(pelunasanUnique)}",
                                            style: const TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Divider(
                                        color: Colors.black12,
                                        thickness: 1,
                                        height: 1,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              "Total Pembayaran",
                                              style: TextStyle(
                                                color: Colors.black87,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              "Pembayaran Pelunasan",
                                              style: TextStyle(
                                                color: Colors.orange.shade800,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          Formatter.formatPrice(
                                            remainingAmount,
                                          ),
                                          style: TextStyle(
                                            color: Colors.orange.shade800,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              );
                            } else {
                              // === 3. Full Payment ===
                              final labelPembayaran = isPrivateTrip
                                  ? "Private Trip"
                                  : "Open Trip";
                              int uniquePrice = uniqueNumberItem != null
                                  ? parseIntSafe(uniqueNumberItem["price"])
                                  : 0;

                              if (isPending) {
                                final details =
                                    booking["payment"]?["details"]
                                        as List<dynamic>? ??
                                    [];
                                final pendingDetail = details.firstWhere(
                                  (d) =>
                                      (d["status"] ?? "")
                                          .toString()
                                          .toUpperCase() ==
                                      "PENDING",
                                  orElse: () => null,
                                );
                                if (pendingDetail != null) {
                                  final allItems =
                                      booking["items"] as List<dynamic>? ?? [];
                                  final uniqueItem = allItems.firstWhere(
                                    (item) =>
                                        item["name"]
                                                ?.toString()
                                                .toLowerCase() ==
                                            "unique number" &&
                                        item["paymentId"] ==
                                            pendingDetail["id"],
                                    orElse: () => null,
                                  );
                                  if (uniqueItem != null) {
                                    uniquePrice = parseIntSafe(
                                      uniqueItem["price"],
                                    );
                                  }
                                }
                              }

                              return Column(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Divider(
                                      color: Colors.black12,
                                      thickness: 1,
                                      height: 1,
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        labelPembayaran,
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        Formatter.formatPrice(
                                          finalPrice - uniquePrice,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (uniquePrice > 0) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "Nomor Unik",
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          "+ ${Formatter.formatPrice(uniquePrice)}",
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Divider(
                                      color: Colors.black12,
                                      thickness: 1,
                                      height: 1,
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            "Total Tagihan",
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            paymentStatus == "paid"
                                                ? "Pembayaran Sukses"
                                                : "Pembayaran Saat Ini",
                                            style: TextStyle(
                                              color: paymentStatus == "paid"
                                                  ? Colors.green
                                                  : Colors.orange.shade800,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        Formatter.formatPrice(finalPrice),
                                        style: TextStyle(
                                          color: Colors.orange.shade800,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  //* Expandable Section: Bantu Kami Jadi Lebih Baik
                  //* H-6 jam dari 00:00 WIB hari terakhir trip
                  if (canShowFeedback)
                    _buildExpandableSection(
                      title: "Bantu Kami Jadi Lebih Baik",
                      isExpanded: _isFeedbackExpanded,
                      onTap: () => setState(
                        () => _isFeedbackExpanded = !_isFeedbackExpanded,
                      ),
                      child: _buildFeedbackContent(),
                    ),

                  //* Expandable Section: Peserta dalam Pesanan Ini
                  _buildExpandableSection(
                    title: "Peserta Dalam Pesanan Ini",
                    isExpanded: _isPesertaExpanded,
                    onTap: () => setState(
                      () => _isPesertaExpanded = !_isPesertaExpanded,
                    ),
                    child: Column(
                      children: [
                        ...List.generate(participants.length, (index) {
                          final p = participants[index];

                          return _buildParticipantCard(
                            index: index,
                            name: p["name"] ?? "-",
                            email:
                                (p["email"] == null ||
                                    p["email"].toString().trim().isEmpty)
                                ? "-"
                                : p["email"],
                            phone: p["phone"] ?? "-",
                            meetingPoint: p["meetingPoint"] ?? "-",
                          );
                        }),

                        //* Tambah Peserta button — only for Private Trip
                        if (isPrivateTrip && tripStatus == "pending") ...[
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: participants.length >= 15
                                    ? Colors.grey.shade300
                                    : Colors.blue,
                                foregroundColor: participants.length >= 15
                                    ? Colors.grey.shade500
                                    : Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: participants.length >= 15
                                  ? null
                                  : () async {
                                      final bookingId =
                                          (booking["id"] as num?)?.toInt() ??
                                          (booking["bookingId"] as num?)
                                              ?.toInt() ??
                                          0;
                                      final int? tripIdVal =
                                          (trip["id"] as num?)?.toInt();
                                      final destinations = trip["destinations"];
                                      final int? destinationIdVal =
                                          (destinations is List &&
                                              destinations.isNotEmpty)
                                          ? (destinations[0]["id"] as num?)
                                                ?.toInt()
                                          : null;
                                      final messenger = ScaffoldMessenger.of(
                                        context,
                                      );
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PrivateAddParticipant(
                                            bookingId: bookingId,
                                            tripId: tripIdVal,
                                            destinationId: destinationIdVal,
                                            meetingPoints: meetingPoints,
                                            tripImage: trip["image"]
                                                ?.toString(),
                                            tripDate: tripDate["date"]
                                                ?.toString(),
                                            tripTitle: trip["title"]
                                                ?.toString(),
                                            tripSubtitle: trip["subtitle"]
                                                ?.toString(),
                                            pricePerPax: tripPrice,
                                            existingParticipantsCount:
                                                participants.length,
                                          ),
                                        ),
                                      );
                                      if (result != null && mounted) {
                                        await _refreshBooking();
                                        messenger.showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Peserta berhasil ditambahkan!',
                                            ),
                                            backgroundColor: Colors.green,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.group_add_rounded,
                                    size: 22,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Tambah Peserta',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        const Text(
                          "Pastikan data sudah sesuai ya! ✨",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),

                  if (paymentStatus != "expired" &&
                      tripStatus != "depart" &&
                      tripStatus != "done")
                    //* Expandable Section: Informasi Trip
                    _buildExpandableSection(
                      title: "Informasi Penting",
                      isExpanded: _isInfoExpanded,
                      onTap: () =>
                          setState(() => _isInfoExpanded = !_isInfoExpanded),
                      child: Column(
                        children: [
                          _buildInfoItem(
                            icon: Icons.info_outline,
                            iconColor: Colors.blue,
                            iconBgColor: Colors.blue.shade50,
                            title: "Keputusan Trip",
                            description: Text.rich(
                              TextSpan(
                                text:
                                    "Kami akan menginformasikan keputusan berangkat/tidaknya trip ini pada tanggal ",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: Formatter.formatDateOfBirth(
                                      decisionDate,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoItem(
                            icon: Icons.calendar_month,
                            iconColor: Colors.purple,
                            iconBgColor: Colors.purple.shade50,
                            title: "Jadwal Pelunasan",
                            description: Text(
                              "Sisa tagihan pokok paling lambat H-7 sebelum keberangkatan trip.",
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
                  if (paymentStatus != "expired" &&
                      tripStatus != "depart" &&
                      tripStatus != "done" &&
                      tripStatus != "cancel")
                    _buildExpandableSection(
                      title: "Bantu Agar Trip Ini Berjalan",
                      isExpanded: _isShareExpanded,
                      onTap: () =>
                          setState(() => _isShareExpanded = !_isShareExpanded),
                      child: Column(
                        children: [
                          Text(
                            "Yuk, bantu share ke teman-teman kamu supaya kuota trip cepat terpenuhi.",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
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

                  SizedBox(
                    height:
                        (activeDetailStatus == "pending" ||
                            paymentStatus == "partial" ||
                            paymentStatus == "partial_paid")
                        ? 190
                        : 140,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomSheet: Builder(
        builder: (context) {
          final bool isDpScheme =
              booking["paymentScheme"]?.toString().toUpperCase() == "DP";
          final bool isDpPending =
              isDpScheme &&
              activeDetailStatus == "pending" &&
              booking["dpPaid"] != true;
          final bool isFullyPaid = activeDetailStatus == "paid";

          if (isFullyPaid) {
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "STATUS PEMBAYARAN",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_outline,
                                  color: Colors.green,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  "Telah Lunas Semua",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final details =
                                booking["payment"]?["details"]
                                    as List<dynamic>? ??
                                [];
                            final paidDetail = details.lastWhere(
                              (d) =>
                                  (d["status"] ?? "")
                                      .toString()
                                      .toUpperCase() ==
                                  "PAID",
                              orElse: () =>
                                  details.isNotEmpty ? details.last : null,
                            );

                            final invoiceUrl =
                                paidDetail?["xenditInvoiceUrl"]?.toString() ??
                                booking["payment"]?["invoice_url"]
                                    ?.toString() ??
                                booking["payment"]?["invoiceUrl"]?.toString() ??
                                booking["invoiceUrl"]?.toString();

                            if (invoiceUrl != null && invoiceUrl.isNotEmpty) {
                              final uri = Uri.parse(invoiceUrl);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                );
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Tidak dapat membuka invoice.",
                                      ),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Invoice belum tersedia."),
                                    backgroundColor: Colors.orange,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.download,
                            size: 16,
                            color: Colors.black87,
                          ),
                          label: const Text(
                            "Riwayat Invoice",
                            style: TextStyle(color: Colors.black87),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _openWhatsApp,
                      icon: const Icon(FontAwesomeIcons.whatsapp, size: 20),
                      label: const Text(
                        "Hubungi Admin",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }

          if (isDpPending) {
            int dpGrossAmount = finalPrice;
            final details =
                booking["payment"]?["details"] as List<dynamic>? ?? [];
            final dpDetail = details.firstWhere(
              (d) =>
                  (d["orderId"] ?? "").toString().toUpperCase().contains("-DP"),
              orElse: () => details.firstWhere(
                (d) =>
                    (d["status"] ?? "").toString().toUpperCase() == "EXPIRED",
                orElse: () => null,
              ),
            );
            if (dpDetail != null) {
              dpGrossAmount = parseIntSafe(dpDetail["grossAmount"]);
              if (dpGrossAmount == 0) {
                dpGrossAmount = parseIntSafe(dpDetail["amount"]);
              }
            }

            final xenditUrl = dpDetail?["xenditInvoiceUrl"]?.toString();
            final bool isDpExpired =
                (dpDetail?["status"] ?? "").toString().toUpperCase() ==
                "EXPIRED";

            return Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "TOTAL PEMBAYARAN (DP)",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Formatter.formatPrice(dpGrossAmount),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            if (xenditUrl != null && xenditUrl.isNotEmpty) {
                              final uri = Uri.parse(xenditUrl);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                );
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Tidak dapat membuka invoice.",
                                      ),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Invoice belum tersedia."),
                                    backgroundColor: Colors.orange,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.download,
                            size: 16,
                            color: Colors.black87,
                          ),
                          label: const Text(
                            "Invoice",
                            style: TextStyle(color: Colors.black87),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: ElevatedButton.icon(
                            onPressed: _openWhatsApp,
                            icon: const Icon(
                              FontAwesomeIcons.whatsapp,
                              size: 20,
                            ),
                            label: const Text(
                              "Admin",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 53),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 53),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              if (isDpExpired) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Link pembayaran sudah kadaluwarsa. Silakan melakukan pembelian ulang",
                                    ),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                return;
                              }
                              if (xenditUrl != null && xenditUrl.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        PaymentWebView(paymentUrl: xenditUrl),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Link pembayaran sudah kadaluwarsa. Silakan melakukan pembelian ulang",
                                    ),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            child: const Text(
                              "Bayar DP Sekarang",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }

          // DP sudah PAID tapi Pelunasan (FINAL) masih EXPIRED
          final bool isDpFinalExpired = () {
            if (!isDpScheme) return false;
            if (booking["dpPaid"] != true) return false;
            final details =
                booking["payment"]?["details"] as List<dynamic>? ?? [];
            final finalDetail = details.firstWhere(
              (d) => (d["orderId"] ?? "").toString().toUpperCase().contains(
                "-FINAL",
              ),
              orElse: () => details.firstWhere(
                (d) =>
                    (d["status"] ?? "").toString().toUpperCase() == "EXPIRED",
                orElse: () => null,
              ),
            );
            return finalDetail != null &&
                (finalDetail["status"] ?? "").toString().toUpperCase() ==
                    "EXPIRED";
          }();

          if (isDpFinalExpired) {
            final bool repaymentPastDueDateFinal =
                booking["repaymentPastDueDate"] == true;

            int remainingAmount = parseIntSafe(
              booking["payment"]?["remainingAmount"],
            );
            if (remainingAmount <= 0) {
              final int totalTagihan = parseIntSafe(
                booking["payment"]?["totalAmount"] ?? booking["amount"],
              );
              final details =
                  booking["payment"]?["details"] as List<dynamic>? ?? [];
              final dpDetail = details.firstWhere(
                (d) => (d["orderId"] ?? "").toString().toUpperCase().contains(
                  "-DP",
                ),
                orElse: () => details.firstWhere(
                  (d) => (d["status"] ?? "").toString().toUpperCase() == "PAID",
                  orElse: () => null,
                ),
              );
              final int dpPaid = parseIntSafe(dpDetail?["grossAmount"]);
              remainingAmount = totalTagihan - dpPaid;
            }

            return Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "SISA PELUNASAN POKOK",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              Formatter.formatPrice(remainingAmount),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: ElevatedButton.icon(
                            onPressed: _openWhatsApp,
                            icon: const Icon(
                              FontAwesomeIcons.whatsapp,
                              size: 20,
                            ),
                            label: const Text("Admin"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (repaymentPastDueDateFinal) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Link pembayaran sudah kadaluwarsa. Silakan melakukan pembelian ulang",
                                    ),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                return;
                              }

                              final bookingId =
                                  (booking["id"] as num?)?.toInt() ??
                                  (booking["bookingId"] as num?)?.toInt() ??
                                  0;

                              final Map<String, dynamic> tripMap =
                                  Map<String, dynamic>.from(
                                    (booking["trip"] is Map<String, dynamic>)
                                        ? booking["trip"]
                                        : {},
                                  );
                              if (tripMap["image"] != null &&
                                  tripMap["images"] == null) {
                                tripMap["images"] = [tripMap["image"]];
                              }

                              final Map<String, dynamic> tripDateMap =
                                  (booking["tripDate"] is Map<String, dynamic>)
                                  ? booking["tripDate"]
                                  : {};
                              final AvailableDate? selectedDate =
                                  tripDateMap.isNotEmpty
                                  ? AvailableDate.fromJson(tripDateMap)
                                  : null;

                              final int totalOrder = parseIntSafe(
                                booking["totalOrder"] ?? booking["slots"] ?? 1,
                              );

                              if (context.mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OrderSummary(
                                      trip: Trip.fromJson(tripMap),
                                      participants: participants,
                                      totalOrder: totalOrder,
                                      totalTripPrice: remainingAmount,
                                      isPrivateTrip:
                                          tripMap["isPrivateTrip"] == true ||
                                          tripMap["isPrivate"] == true,
                                      repaymentBookingId: bookingId,
                                      remainingAmount: remainingAmount,
                                      selectedDate: selectedDate,
                                    ),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              "Bayar Pelunasan",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }

          if (paymentStatus == "partial") {
            int remainingAmount = parseIntSafe(
              booking["payment"]?["remainingAmount"],
            );
            if (remainingAmount <= 0) {
              int totalTagihan = parseIntSafe(
                booking["payment"]?["totalAmount"] ?? booking["amount"],
              );
              remainingAmount = totalTagihan - finalPrice;
            }

            int tagihanAkhir = remainingAmount;
            if (uniqueNumberItem != null) {
              tagihanAkhir;
            }

            final bool repaymentPastDueDate =
                booking["repaymentPastDueDate"] == true;

            return Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "SISA PELUNASAN POKOK",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              Formatter.formatPrice(tagihanAkhir),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            // Cari URL invoice dari payment details
                            final details =
                                booking["payment"]?["details"]
                                    as List<dynamic>? ??
                                [];

                            // Prioritaskan detail berstatus PAID
                            final paidDetail = details.firstWhere(
                              (d) =>
                                  (d["status"] ?? "")
                                      .toString()
                                      .toUpperCase() ==
                                  "PAID",
                              orElse: () =>
                                  details.isNotEmpty ? details.last : null,
                            );

                            final invoiceUrl =
                                paidDetail?["xenditInvoiceUrl"]?.toString() ??
                                booking["payment"]?["invoice_url"]
                                    ?.toString() ??
                                booking["payment"]?["invoiceUrl"]?.toString() ??
                                booking["invoiceUrl"]?.toString();

                            if (invoiceUrl != null && invoiceUrl.isNotEmpty) {
                              final uri = Uri.parse(invoiceUrl);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                );
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Tidak dapat membuka invoice.",
                                      ),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Invoice belum tersedia."),
                                    backgroundColor: Colors.orange,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.download,
                            size: 16,
                            color: Colors.black87,
                          ),
                          label: const Text(
                            "Invoice",
                            style: TextStyle(color: Colors.black87),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: ElevatedButton.icon(
                            onPressed: _openWhatsApp,
                            icon: const Icon(
                              FontAwesomeIcons.whatsapp,
                              size: 20,
                            ),
                            label: const Text("Admin"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (repaymentPastDueDate) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Link pembayaran sudah kadaluwarsa. Silakan melakukan pembelian ulang",
                                    ),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                return;
                              }

                              final pendingPayment = paymentDetailsList
                                  .lastWhere(
                                    (d) =>
                                        (d["status"] ?? "")
                                                .toString()
                                                .toUpperCase() ==
                                            "PENDING" &&
                                        d["xenditInvoiceUrl"] != null &&
                                        d["xenditInvoiceUrl"]
                                            .toString()
                                            .isNotEmpty,
                                    orElse: () => null,
                                  );

                              if (pendingPayment != null) {
                                final invoiceUrl =
                                    pendingPayment["xenditInvoiceUrl"]
                                        .toString();
                                if (context.mounted) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PaymentWebView(
                                        paymentUrl: invoiceUrl,
                                      ),
                                    ),
                                  );
                                }
                                return;
                              }

                              final bookingId =
                                  (booking["id"] as num?)?.toInt() ??
                                  (booking["bookingId"] as num?)?.toInt() ??
                                  0;

                              final Map<String, dynamic> tripMap =
                                  Map<String, dynamic>.from(
                                    (booking["trip"] is Map<String, dynamic>)
                                        ? booking["trip"]
                                        : {},
                                  );
                              if (tripMap["image"] != null &&
                                  tripMap["images"] == null) {
                                tripMap["images"] = [tripMap["image"]];
                              }

                              final Map<String, dynamic> tripDateMap =
                                  (booking["tripDate"] is Map<String, dynamic>)
                                  ? booking["tripDate"]
                                  : {};
                              final AvailableDate? selectedDate =
                                  tripDateMap.isNotEmpty
                                  ? AvailableDate.fromJson(tripDateMap)
                                  : null;

                              final int totalOrder = parseIntSafe(
                                booking["totalOrder"] ?? booking["slots"] ?? 1,
                              );

                              if (context.mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OrderSummary(
                                      trip: Trip.fromJson(tripMap),
                                      participants: participants,
                                      totalOrder: totalOrder,
                                      totalTripPrice: remainingAmount,
                                      isPrivateTrip:
                                          tripMap["isPrivateTrip"] == true ||
                                          tripMap["isPrivate"] == true,
                                      repaymentBookingId: bookingId,
                                      remainingAmount: remainingAmount,
                                      selectedDate: selectedDate,
                                    ),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              "Bayar Pelunasan",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }

          return Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //* Continue Payment Button (Pending)
                if (activeDetailStatus == "pending" &&
                    paymentDetailsList.any(
                      (d) =>
                          (d["status"] ?? "").toString().toUpperCase() ==
                              "PENDING" &&
                          d["xenditInvoiceUrl"] != null,
                    ))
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
                        // URL ada di payment.details, cari yang PENDING dulu
                        final details =
                            booking["payment"]?["details"] as List<dynamic>? ??
                            [];
                        final pendingDetail = details.firstWhere(
                          (d) =>
                              (d["status"] ?? "").toString().toUpperCase() ==
                              "PENDING",
                          orElse: () =>
                              details.isNotEmpty ? details.last : null,
                        );
                        final xenditUrl = pendingDetail?["xenditInvoiceUrl"]
                            ?.toString();

                        if (xenditUrl != null &&
                            xenditUrl.toString().isNotEmpty) {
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
                              content: Text(
                                "Link pembayaran sudah kadaluwarsa. Silakan melakukan pembelian ulang",
                              ),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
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
                ElevatedButton.icon(
                  onPressed: _openWhatsApp,
                  icon: const Icon(FontAwesomeIcons.whatsapp, size: 20),
                  label: const Text(
                    "Hubungi Admin",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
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
            color: Colors.black.withValues(alpha: 0.05),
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

  Widget _buildFeedbackContent() {
    final booking = widget.trip;
    final bool hasFeedback = booking["hasFeedback"] == true;
    final int avgIndex = _getAverageFeedbackIndex(booking);

    //* After feedback submitted
    if (hasFeedback) {
      final List<String> docs = _documentationLinks;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  "Terima Kasih!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  "Review kamu membantu traveler lain memilih trip terbaik. Dokumentasi foto perjalananmu siap diunduh.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Average emoji row (read-only)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              final displayIndex = avgIndex >= 0 ? avgIndex : _selectedRating;
              final isSelected = index == displayIndex;
              final List<IconData> icons = [
                Icons.sentiment_very_dissatisfied,
                Icons.sentiment_dissatisfied,
                Icons.sentiment_neutral,
                Icons.sentiment_satisfied,
                Icons.sentiment_very_satisfied,
              ];
              return Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFFFF7CE)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(14),
                  border: isSelected
                      ? Border.all(color: const Color(0xFFFFD604), width: 2)
                      : null,
                ),
                child: Icon(
                  icons[index],
                  size: 28,
                  color: isSelected
                      ? const Color(0xFF25A6DD)
                      : Colors.grey.shade400,
                ),
              );
            }),
          ),

          // Documentation links
          if (_isLoadingDocs) ...[
            const SizedBox(height: 20),
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ] else if (docs.isNotEmpty) ...[
            const SizedBox(height: 20),
            ...List.generate(docs.length, (i) {
              final url = docs[i].toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Dokumentasi ${i + 1}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              url,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.blue.shade400,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () async {
                            final uri = Uri.parse(url);
                            try {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.inAppBrowserView,
                              );
                              debugPrint("Berhasil: $uri");
                            } catch (_) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.platformDefault,
                              );
                              debugPrint("Gagal: $uri");
                            }
                          },
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ] else ...[
            //* Empty state: documentation not available yet
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 56,
                        color: Colors.grey.shade400,
                      ),
                      Positioned(
                        bottom: -2,
                        right: -2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.error_outline,
                            size: 20,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Dokumentasi Belum Tersedia",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Tautan dokumentasi sedang diproses\ndan akan muncul di sini setelah selesai.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    }

    //* Before feedback submitted
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Gimana pengalaman kamu trip bersama Travel Buddies?",
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (index) => _buildEmojiItem(index)),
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
      onTap: () async {
        setState(() {
          _selectedRating = index;
        });

        // Navigate to feedback page after selecting emoji
        final booking = widget.trip;
        final Map<String, dynamic> trip =
            (booking["trip"] is Map<String, dynamic>) ? booking["trip"] : {};
        final Map<String, dynamic> tripDate =
            (booking["tripDate"] is Map<String, dynamic>)
            ? booking["tripDate"]
            : {};

        final bookingId = booking["bookingId"] as int? ?? 0;
        final tripTitle = trip["title"]?.toString() ?? "-";
        final tripType = trip["type"]?.toString() ?? "open";

        DateTime parsedDate = DateTime.now();
        try {
          if (tripDate["date"] != null) {
            parsedDate = DateTime.parse(tripDate["date"].toString());
          }
        } catch (_) {}

        final result = await Navigator.push<int>(
          context,
          MaterialPageRoute(
            builder: (_) => FeedBack(
              trip: booking,
              bookingId: bookingId,
              tripTitle: tripTitle,
              tripType: tripType,
              date: parsedDate,
            ),
          ),
        );

        // Update the displayed emoji to show the average score
        if (result != null && mounted) {
          setState(() {
            (widget.trip)["hasFeedback"] = true;
            _selectedRating = result;
          });
          // Fetch docs now that feedback is submitted
          _fetchDocumentationLinks();
        } else if (mounted) {
          // User came back without submitting — clear selection
          setState(() {
            _selectedRating = null;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7CE) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: const Color(0xFFFFD604), width: 2)
              : null,
        ),
        child: Icon(
          icons[index],
          size: 30,
          color: isSelected ? const Color(0xFF25A6DD) : Colors.grey.shade600,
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
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() {
              _participantExpandedState[index] = !isExpanded;
            }),
            borderRadius: isExpanded
                ? const BorderRadius.vertical(top: Radius.circular(12))
                : BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD7EDFF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Color(0xFF1B75BC),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey.shade500,
                  ),
                ],
              ),
            ),
          ),

          if (isExpanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoCell(Icons.email_outlined, email),
                  const SizedBox(height: 6),
                  _infoCell(
                    Icons.location_on_outlined,
                    meetingPoint.isNotEmpty ? meetingPoint : "-",
                  ),
                  const SizedBox(height: 6),
                  _infoCell(Icons.phone_outlined, _formatPhone(phone)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoCell(IconData icon, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  // String _mapCustomerTypeLabel(String? customerType) {
  //   switch (customerType) {
  //     case "ADULT":       return "Dewasa (WNI)";
  //     case "CHILD":       return "Anak-Anak (WNI)";
  //     case "FOREIGN":     return "Dewasa (WNA)";
  //     case "FOREIGNCHILD": return "Anak-Anak (WNA)";
  //     default:            return "-";
  //   }
  // }

  String _formatPhone(String raw) {
    if (raw == "-" || raw.isEmpty) return "-";
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return raw;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  Widget _buildInfoItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required Widget description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
              description,
            ],
          ),
        ),
      ],
    );
  }

  String _mapPaymentMethod(dynamic methodId) {
    if (methodId == null) return "-";
    final normalized = methodId.toString().toUpperCase();
    return _paymentMethodTitles[normalized] ?? methodId.toString();
  }

  String _formatPaymentMethod(dynamic methodId) {
    if (methodId == null) return "-";
    return methodId.toString().toUpperCase().replaceAll("_", " ");
  }

  // void _showAllPaymentStatusModal(
  //   BuildContext context,
  //   List<dynamic> paymentDetailsList,
  //   int finalPrice,
  // ) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (context) {
  //       return Container(
  //         decoration: const BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.only(
  //             topLeft: Radius.circular(24),
  //             topRight: Radius.circular(24),
  //           ),
  //         ),
  //         padding: const EdgeInsets.all(16),
  //         // Limit height so it scrolls if too many payments
  //         constraints: BoxConstraints(
  //           maxHeight: MediaQuery.of(context).size.height * 0.8,
  //         ),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             // Header
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 IconButton(
  //                   icon: const Icon(Icons.close),
  //                   onPressed: () => Navigator.pop(context),
  //                 ),
  //                 const Text(
  //                   "Status Pembayaran",
  //                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //                 ),
  //                 const SizedBox(width: 48), // Balance header
  //               ],
  //             ),
  //             const SizedBox(height: 16),
  //             // List of payments
  //             Flexible(
  //               child: ListView.builder(
  //                 shrinkWrap: true,
  //                 itemCount: paymentDetailsList.length,
  //                 itemBuilder: (context, index) {
  //                   // Reverse index to show latest first
  //                   final actualIndex = paymentDetailsList.length - 1 - index;
  //                   final detail = paymentDetailsList[actualIndex];

  //                   final status =
  //                       detail["status"]?.toString().toUpperCase() ?? "PENDING";
  //                   int totalAmount = 0;
  //                   if (detail["grossAmount"] != null) {
  //                     totalAmount =
  //                         int.tryParse(detail["grossAmount"].toString()) ?? 0;
  //                   } else if (detail["amount"] != null) {
  //                     totalAmount =
  //                         int.tryParse(detail["amount"].toString()) ?? 0;
  //                   } else if (detail["totalAmount"] != null) {
  //                     totalAmount =
  //                         int.tryParse(detail["totalAmount"].toString()) ?? 0;
  //                   }
  //                   if (totalAmount == 0) {
  //                     totalAmount = finalPrice;
  //                   }
  //                   final methodId = detail["method"];
  //                   final methodLabel = _mapPaymentMethod(methodId);
  //                   final methodName = _formatPaymentMethod(methodId);

  //                   String paymentStatusText = "-";
  //                   Color paymentStatusColor = Colors.black;
  //                   Color paymentStatusBgColor = Colors.grey.shade200;

  //                   switch (status.toLowerCase()) {
  //                     case "expired":
  //                       paymentStatusText = "Expired";
  //                       paymentStatusColor = const Color(0xFFFE5E00);
  //                       paymentStatusBgColor = const Color(0xFFFFE6D7);
  //                       break;
  //                     case "pending":
  //                       paymentStatusText = "Menunggu Pembayaran";
  //                       paymentStatusColor = Colors.blue;
  //                       paymentStatusBgColor = Colors.blue.shade50;
  //                       break;
  //                     case "paid":
  //                       paymentStatusText = "Lunas";
  //                       paymentStatusColor = Colors.green;
  //                       paymentStatusBgColor = Colors.green.shade50;
  //                       break;
  //                   }

  //                   return Container(
  //                     margin: const EdgeInsets.only(bottom: 24),
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         // Status box
  //                         Container(
  //                           padding: const EdgeInsets.all(12),
  //                           decoration: BoxDecoration(
  //                             color: Colors.grey.shade200,
  //                             borderRadius: BorderRadius.circular(10),
  //                           ),
  //                           child: Row(
  //                             children: [
  //                               Container(
  //                                 padding: const EdgeInsets.all(4),
  //                                 decoration: BoxDecoration(
  //                                   color: paymentStatusBgColor,
  //                                   borderRadius: BorderRadius.circular(10),
  //                                   shape: BoxShape.rectangle,
  //                                 ),
  //                                 child: Icon(
  //                                   status == "PAID"
  //                                       ? Icons.check_circle
  //                                       : status == "PENDING"
  //                                       ? Icons.access_time
  //                                       : Icons.cancel,
  //                                   color: paymentStatusColor,
  //                                   size: 24,
  //                                 ),
  //                               ),
  //                               const SizedBox(width: 12),
  //                               Expanded(
  //                                 child: Column(
  //                                   crossAxisAlignment:
  //                                       CrossAxisAlignment.start,
  //                                   children: [
  //                                     Text(
  //                                       'Status Pembayaran ${actualIndex + 1}',
  //                                       style: const TextStyle(
  //                                         fontSize: 13,
  //                                         color: Colors.black,
  //                                       ),
  //                                     ),
  //                                     const SizedBox(height: 2),
  //                                     Text(
  //                                       paymentStatusText,
  //                                       style: TextStyle(
  //                                         fontSize: 14,
  //                                         fontWeight: FontWeight.bold,
  //                                         color: paymentStatusColor,
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               ),
  //                               Text(
  //                                 status.toLowerCase() != "pending" &&
  //                                         status.toLowerCase() != "paid"
  //                                     ? "Rp -"
  //                                     : Formatter.formatPrice(totalAmount),
  //                                 style: TextStyle(
  //                                   fontWeight: FontWeight.bold,
  //                                   fontSize: 14,
  //                                   color:
  //                                       status.toLowerCase() != "pending" &&
  //                                           status.toLowerCase() != "paid"
  //                                       ? const Color(0xFFFE5E00)
  //                                       : Colors.black,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                         const SizedBox(height: 12),
  //                         // Payment method
  //                         Row(
  //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             const Text(
  //                               "Metode Pembayaran",
  //                               style: TextStyle(
  //                                 fontSize: 13,
  //                                 fontWeight: FontWeight.w500,
  //                               ),
  //                             ),
  //                             Column(
  //                               crossAxisAlignment: CrossAxisAlignment.end,
  //                               children: [
  //                                 Text(
  //                                   methodLabel == "Virtual Account"
  //                                       ? "Bank $methodName"
  //                                       : methodName,
  //                                   style: const TextStyle(
  //                                     fontSize: 14,
  //                                     fontWeight: FontWeight.w500,
  //                                   ),
  //                                 ),
  //                                 Text(
  //                                   methodLabel,
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     color: Colors.grey.shade600,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ],
  //                         ),
  //                       ],
  //                     ),
  //                   );
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
}
