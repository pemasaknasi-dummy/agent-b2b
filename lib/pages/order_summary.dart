// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/discount_type.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/payment_method.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/src/payment_webview.dart';
import 'package:travel_buddies_apps/widgets/add_on.dart';
import 'package:travel_buddies_apps/widgets/applicable_promo_card.dart';
import 'package:travel_buddies_apps/widgets/cashback_card.dart';
import 'package:travel_buddies_apps/widgets/modals/terms_condition_modal.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';
import 'package:travel_buddies_apps/widgets/order_summary_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart'
    show SkeletonOrderSummary, SkeletonOrderSummaryBottomBar;
import 'package:travel_buddies_apps/services/analytics_service.dart';
import 'package:travel_buddies_apps/widgets/modals/booking_limit_dialog.dart';

class OrderSummary extends StatefulWidget {
  final Trip trip;
  final AvailableDate? selectedDate;
  final List<Map<String, dynamic>> participants;
  final Map<String, dynamic>? pemesanData;
  final int totalOrder;
  final int totalTripPrice;
  final bool isPrivateTrip;
  final int? repaymentBookingId;
  final int? remainingAmount;

  const OrderSummary({
    super.key,
    required this.trip,
    this.selectedDate,
    required this.participants,
    this.pemesanData,
    required this.totalOrder,
    required this.totalTripPrice,
    this.isPrivateTrip = false,
    this.repaymentBookingId,
    this.remainingAmount,
  });

  @override
  State<OrderSummary> createState() => _OrderSummaryState();
}

enum PromoSource { code, applicable, cashback }

class _OrderSummaryState extends State<OrderSummary> {
  PromoSource? _activePromoSource;
  // ignore: unused_field
  CashbackItem? _selectedCashback;
  DiscountType _voucherDiscountType = DiscountType.fixed;

  bool _showError = false;
  bool _isLoading = true;
  bool _isLoadingSummaryPrice = false;
  bool _isSubmitting = false;

  String? _affiliateLinkSlug;

  int? _userId;
  int _addOnTotal = 0;
  int totalOrder = 4;
  int? _selectedPromoId;
  int _voucherDiscount = 0;
  int? _maximumDiscount; //* Maximum discount cap for percentage discounts

  Map<String, dynamic>? _summaryPriceData;
  // ignore: unused_field
  Map<String, dynamic>? _selectedPromo;
  Map<String, dynamic>? _selectedApplicablePromo;
  Map<String, String>? selectedPayment;
  List<Map<String, dynamic>> selectedAddOns = [];
  List<Map<String, dynamic>> participantList = [];

  String? _paymentOption;
  final TextEditingController _dpAmountController = TextEditingController();
  final FocusNode _dpFocusNode = FocusNode();

  int get unitPrice {
    if (widget.isPrivateTrip) {
      if (widget.selectedDate != null) {
        for (var season in widget.trip.seasonalPrices) {
          if (season.startDate != null && season.endDate != null) {
            DateTime start = DateTime.parse(season.startDate!.substring(0, 10));
            DateTime end = DateTime.parse(season.endDate!.substring(0, 10));
            start = DateTime(start.year, start.month, start.day);
            end = DateTime(end.year, end.month, end.day);
            DateTime compareDate = DateTime(
              widget.selectedDate!.date.year,
              widget.selectedDate!.date.month,
              widget.selectedDate!.date.day,
            );

            if ((compareDate.isAfter(start) ||
                    compareDate.isAtSameMomentAs(start)) &&
                (compareDate.isBefore(end) ||
                    compareDate.isAtSameMomentAs(end))) {
              if (season.tiers.isNotEmpty) {
                return season.tiers
                    .firstWhere(
                      (t) => t.pax == widget.totalOrder,
                      orElse: () => season.tiers.last,
                    )
                    .price;
              }
            }
          }
        }
      }
      if (widget.trip.guaranteeTiers.isNotEmpty) {
        return widget.trip.guaranteeTiers
            .firstWhere(
              (t) => t.pax == widget.totalOrder,
              orElse: () => widget.trip.guaranteeTiers.last,
            )
            .price;
      }
      return widget.trip.privateTripPrice ?? widget.trip.price;
    }

    //* Check if selected date has special price
    if (widget.selectedDate != null &&
        widget.selectedDate!.price != null &&
        widget.selectedDate!.price! > 0) {
      return widget.selectedDate!.price!;
    }

    //* Check if trip has promo price
    if (widget.trip.promoPrice != null &&
        widget.trip.promoPrice! > 0 &&
        widget.trip.promoPrice! < widget.trip.price) {
      return widget.trip.promoPrice!;
    }

    //* Return default price
    return widget.trip.price;
  }

  int get serverDiscount {
    return (_summaryPriceData?['discountValue'] as num?)?.toInt() ?? 0;
  }

  int get serverTotalAmount {
    return (_summaryPriceData?['basePublicPrice'] as num?)?.toInt() ?? 0;
  }

  int get serverDpTotalAmount {
    return (_summaryPriceData?['totalAmount'] as num?)?.toInt() ?? 0;
  }

  int get serverRemainingAmount {
    return (_summaryPriceData?['remainingAmount'] as num?)?.toInt() ?? 0;
  }

  String get rewardBannerMessage {
    final rewardType = _selectedApplicablePromo?['rewardType']?.toString();

    if (rewardType == 'cashback_voucher') {
      return 'Kamu akan mendapatkan cashback sebesar ${Formatter.formatPrice(serverDiscount)}';
    }

    if (rewardType == 'direct_discount') {
      return 'Kamu akan mendapatkan potongan sebesar ${Formatter.formatPrice(serverDiscount)}';
    }

    return '';
  }

  bool get hasServerData => _summaryPriceData != null;

  final List<TextEditingController> pesertaControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  bool get dpEligible {
    if (widget.isPrivateTrip) return false;
    if (widget.selectedDate == null) return true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final departure = widget.selectedDate!.date;
    final departureDate = DateTime(
      departure.year,
      departure.month,
      departure.day,
    );
    return departureDate.difference(today).inDays >= 8;
  }

  @override
  void initState() {
    super.initState();

    if (widget.repaymentBookingId != null || !dpEligible) {
      _paymentOption = 'full';
    }

    if (widget.trip.dpEnabled) {
      final initialDp = (widget.trip.dpMinimumAmount ?? 0) * widget.totalOrder;
      final formatted = NumberFormat('#,###', 'id_ID').format(initialDp);
      _dpAmountController.text = formatted;

      _dpAmountController.addListener(() {
        final text = _dpAmountController.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (text.isNotEmpty) {
          int val = int.parse(text);
          final formattedVal = NumberFormat('#,###', 'id_ID').format(val);
          if (_dpAmountController.text != formattedVal) {
            _dpAmountController.value = TextEditingValue(
              text: formattedVal,
              selection: TextSelection.collapsed(offset: formattedVal.length),
            );
          }
        }
      });

      _dpFocusNode.addListener(() {
        if (!_dpFocusNode.hasFocus) {
          final text = _dpAmountController.text.replaceAll(
            RegExp(r'[^0-9]'),
            '',
          );
          final val = text.isEmpty ? 0 : int.parse(text);
          final minDp = widget.trip.dpMinimumAmount ?? 0;
          if (val < minDp) {
            final formattedVal = NumberFormat('#,###', 'id_ID').format(minDp);
            _dpAmountController.text = formattedVal;
          } else {
            // Check max amount based on total
            final int baseTripPrice = serverTotalAmount;
            final int subtotal = baseTripPrice + _addOnTotal;
            final int discountedTotal = subtotal - serverDiscount;
            if (val > discountedTotal && discountedTotal > 0) {
              final formattedVal = NumberFormat(
                '#,###',
                'id_ID',
              ).format(discountedTotal);
              _dpAmountController.text = formattedVal;
            }
          }
          // Re-fetch summary price so the API returns correct dpAmount,
          // remainingAmount and admin fee based on the new customDpAmount
          _fetchSummaryPrice(showSkeleton: false);
        }
      });
    }

    _loadUserId();
    _loadData(); //* simulate API or heavy data
    participantList = List<Map<String, dynamic>>.from(widget.participants);
    AnalyticsService.logViewOrderSummary(tripId: widget.trip.id);

    if (widget.trip.destinations.isNotEmpty) {
      final dest = widget.trip.destinations.first;
      final allMeetingPoints = dest.destinationMeetingPoints;

      String formatMeetingPointDisplay(DestinationMeetingPoints mp) {
        final location = mp.meetingPoint?.location ?? '-';

        //* Check if time is null or an empty string
        if (mp.time.isNotEmpty) {
          //* If time exists, display the full format
          return "${mp.time} WIB - $location";
        } else {
          //* If time is missing or empty, display only the location
          return location;
        }
      }

      for (var participant in participantList) {
        final id = participant["meetingPointId"];
        if (id != null) {
          DestinationMeetingPoints? match;
          try {
            match = allMeetingPoints.firstWhere((mp) => mp.id == id);
          } catch (e) {
            match = null;
          }

          if (match != null) {
            participant["meetingPoint"] = formatMeetingPointDisplay(match);
          }
        }
      }
    }
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    final affiliateLinkSlug = prefs.getString("affiliateLinkSlug");

    if (userId == null) {
      debugPrint("No userId found in SharedPreferences!");
    } else {
      debugPrint("Loaded userId: $userId");
    }

    setState(() {
      _userId = userId;
      _affiliateLinkSlug = affiliateLinkSlug;
    });
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
    //* Initial summary price fetch (no skeleton) so bottom bar and modal can use API data
    if (widget.selectedDate != null) _fetchSummaryPrice(showSkeleton: false);
  }

  Future<void> _fetchSummaryPrice({bool showSkeleton = true}) async {
    if (widget.selectedDate == null) return;
    if (showSkeleton && mounted) setState(() => _isLoadingSummaryPrice = true);

    Map<String, dynamic>? result;

    if (widget.repaymentBookingId != null) {
      final repaymentBody = {
        "additional_order": selectedAddOns
            .map(
              (a) => {
                "additionalId": a["id"] as int,
                "quantity": (a["quantity"] ?? 0) as int,
              },
            )
            .toList(),
      };
      result = await ApiService.getRepaymentSummaryPrice(
        widget.repaymentBookingId!,
        repaymentBody,
      );
    } else {
      final body = <String, dynamic>{
        if (_userId != null) "userId": _userId,
        "tripId": widget.trip.id,
        if (_activePromoSource == PromoSource.cashback &&
            _selectedPromoId != null)
          "voucherId": _selectedPromoId
        else if (_selectedPromoId != null)
          "promoId": _selectedPromoId,
        "slots": widget.totalOrder,
        "sourceId": 1,
        "paymentScheme": _paymentOption == 'dp' ? "DP" : "FULL",
        if (_paymentOption == 'dp') ...{
          "customDpAmount": () {
            final text = _dpAmountController.text.replaceAll(
              RegExp(r'[^0-9]'),
              '',
            );
            return text.isEmpty ? 0 : int.parse(text);
          }(),
        },
        "participants": widget.participants,
        "additional_order": selectedAddOns
            .map(
              (a) => {
                "name": a["name"] as String,
                "additionalId": a["id"] as int,
                "quantity": (a["quantity"] ?? 0) as int,
              },
            )
            .toList(),
      };

      if (widget.isPrivateTrip) {
        if (widget.selectedDate != null) {
          final d = widget.selectedDate!.date;
          body["date"] =
              "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
        }
      } else {
        if (widget.selectedDate != null) {
          body["tripDateId"] = widget.selectedDate!.id;
        }
      }

      result = await ApiService.getSummaryPrice(body);
    }

    if (result != null &&
        _selectedCashback != null &&
        _activePromoSource == PromoSource.cashback) {
      final items = result['item_details'] as List?;

      if (items != null) {
        for (var item in items) {
          final id = item['id']?.toString().toLowerCase() ?? '';
          final price = (item['price'] as num?)?.toInt() ?? 0;
          final quantity =
              (item['quantity'] as num?)?.toInt() ?? widget.totalOrder;

          // Check if this is ANY discount item
          if (id.contains('promo') ||
              id.contains('voucher') ||
              id.contains('cashback') ||
              price < 0) {
            final voucherLineAmount =
                -_selectedCashback!.voucherAmount * quantity;
            item['name'] = 'Cashback: ${_selectedCashback!.title}';
            item['id'] = 'voucher-${_selectedCashback!.id}';
            item['price'] = -_selectedCashback!.voucherAmount;
            item['quantity'] = quantity;

            final oldTotal = (result['totalAmount'] as num?)?.toInt() ?? 0;
            final oldLineTotal = price * quantity;
            result['totalAmount'] = oldTotal - oldLineTotal + voucherLineAmount;
            break;
          }
        }
      }
    }

    // No client-side totalAmount adjustment needed for DP:
    // The API already returns the correct totalAmount (including admin fee)
    // and remainingAmount when paymentScheme=DP + customDpAmount is sent.

    if (mounted) {
      setState(() {
        _isLoadingSummaryPrice = false;
        _summaryPriceData = result;
      });
    }
  }

  void _clearCashback() {
    setState(() {
      _selectedCashback = null;
      _activePromoSource = null;
      _selectedPromoId = null;
      _voucherDiscount = 0;
      _maximumDiscount = null;
      _voucherDiscountType = DiscountType.fixed;
    });
  }

  Future<void> _processPayment() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      _showMessage("Memproses pembayaran...", success: true);

      //* Helper function to normalize dateOfBirth to ISO format (yyyy-MM-dd)
      String? normalizeDateOfBirth(dynamic dateOfBirth) {
        if (dateOfBirth == null || dateOfBirth.toString().isEmpty) {
          return null;
        }

        final dateStr = dateOfBirth.toString().trim();

        //* If in DD/MM/YYYY format (common UI format)
        if (dateStr.contains('/')) {
          final parts = dateStr.split('/');
          if (parts.length == 3) {
            final day = int.tryParse(parts[0]);
            final month = int.tryParse(parts[1]);
            final year = int.tryParse(parts[2]);
            if (day != null && month != null && year != null) {
              try {
                final date = DateTime(year, month, day);
                //* Return in yyyy-MM-dd format
                return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
              } catch (e) {
                debugPrint("Invalid date format: $dateStr");
                return null;
              }
            }
          }
        }

        //* Try to parse as ISO format or any parseable format
        final parsed = DateTime.tryParse(dateStr);
        if (parsed != null) {
          //* Return date only in yyyy-MM-dd format
          return "${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}";
        }

        debugPrint("Could not parse dateOfBirth: $dateStr");
        return null;
      }

      //* Determine if pemesan is a participant
      final pemesanIsParticipant = widget.pemesanData?["isParticipant"] == true;

      //* Build personInCharge from pemesanData
      final Map<String, dynamic>? personInCharge = widget.pemesanData != null
          ? {
              "name": widget.pemesanData!["name"] ?? "",
              "email": widget.pemesanData!["email"] ?? "",
              "phone": widget.pemesanData!["phone"] ?? "",
              "noKtp": widget.pemesanData!["noKtp"] ?? "",
              "dateOfBirth": normalizeDateOfBirth(
                widget.pemesanData!["dateOfBirth"],
              ),
              "gender": widget.pemesanData!["gender"] ?? "",
              "label": "pic",
            }
          : null;

      //* Build participants list:
      //* - If pemesan IS a participant: slot 0 = full pemesan data (pic), rest = empty
      //* - If pemesan is NOT a participant: all slots = empty (customerType + label only)
      final int slots = widget.totalOrder;
      final List<Map<String, dynamic>> participantForApi = [];

      //* Look up meetingPointId from participantList (stored in participant object, not pemesanData)
      final pemesanParticipant = participantList.firstWhere(
        (p) => p["isPemesan"] == true,
        orElse: () => {},
      );
      final pemesanMeetingPointId = pemesanParticipant["meetingPointId"];

      if (pemesanIsParticipant && widget.pemesanData != null) {
        //* Pemesan ikut — slot 0 dengan data lengkap pemesan sebagai pic
        participantForApi.add({
          "name": widget.pemesanData!["name"] ?? "",
          "email": widget.pemesanData!["email"] ?? "",
          "phone": widget.pemesanData!["phone"] ?? "",
          "noKtp": widget.pemesanData!["noKtp"] ?? "",
          "dateOfBirth": normalizeDateOfBirth(
            widget.pemesanData!["dateOfBirth"],
          ),
          "gender": widget.pemesanData!["gender"] ?? "",
          "meetingPoint": pemesanMeetingPointId?.toString(),
          "customerType": "ADULT",
          "label": "pic",
        });

        //* Sisa slot diisi kosong sebagai participant
        for (int i = 1; i < slots; i++) {
          participantForApi.add({
            "name": "",
            "noKtp": "",
            "dateOfBirth": "",
            "gender": "",
            "phone": "",
            "email": "",
            "customerType": "ADULT",
            "label": "participant",
          });
        }
      } else {
        //* Pemesan tidak ikut — semua slot kosong (hanya customerType dan label)
        for (int i = 0; i < slots; i++) {
          participantForApi.add({
            "name": "",
            "noKtp": "",
            "dateOfBirth": "",
            "gender": "",
            "phone": "",
            "email": "",
            "customerType": "ADULT",
            "label": i == 0 ? "pic" : "participant",
          });
        }
      }

      //* Meeting point: only from pemesan, and only if pemesan is a participant
      List<dynamic> meetingPointIds = [];
      if (pemesanIsParticipant && pemesanMeetingPointId != null) {
        meetingPointIds = [pemesanMeetingPointId];
      }

      //* Add Ons
      final addOns = selectedAddOns
          .map((a) => {"additionalId": a["id"], "quantity": a["quantity"]})
          .toList();

      //* Detect platform automatically
      String sourcePlatform = 'android';
      if (Platform.isIOS) {
        sourcePlatform = 'ios';
      }

      dynamic result;

      if (widget.repaymentBookingId != null) {
        final repaymentPayload = <String, dynamic>{
          "paymentMethod": selectedPayment?["id"],
        };

        if (addOns.isNotEmpty) {
          repaymentPayload["additional_order"] = addOns;
        }

        debugPrint(
          const JsonEncoder.withIndent('  ').convert(repaymentPayload),
        );
        AnalyticsService.logClickKonfirmasiPembayaran();

        result = await ApiService.createRepayment(
          widget.repaymentBookingId!,
          repaymentPayload,
        );
      } else {
        final payload = {
          "userId": _userId,
          "slots": slots,
          if (_activePromoSource == PromoSource.cashback &&
              _selectedCashback != null)
            "voucherId": _selectedCashback!.id
          else
            "promoId": _selectedPromoId,
          "sourceId": 1, //* 1 for apps
          "sourcePlatform": sourcePlatform,
          "participants": participantForApi,
          if (personInCharge != null) "personInCharge": personInCharge,
          "meetingPoint": meetingPointIds,
          "additional_order": addOns,
          "paymentMethod": selectedPayment?["id"],
          if (_paymentOption == 'dp') ...{
            "paymentScheme": "DP",
            "customDpAmount": int.parse(
              _dpAmountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
            ),
          } else
            "paymentScheme": "FULL",
          if (_affiliateLinkSlug != null && _affiliateLinkSlug!.isNotEmpty)
            "affiliateLinkSlug": _affiliateLinkSlug,
        };

        if (widget.isPrivateTrip) {
          if (widget.selectedDate != null) {
            final d = widget.selectedDate!.date;
            payload["date"] =
                "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
          }
        } else {
          if (widget.selectedDate != null) {
            payload["tripDateId"] = widget.selectedDate!.id;
          }
        }

        debugPrint(const JsonEncoder.withIndent('  ').convert(payload));

        AnalyticsService.logClickKonfirmasiPembayaran();

        result = await ApiService.createBooking(widget.trip.id, payload);
      }

      if (result == null || result["error"] != null) {
        if (result != null && result["code"] == "BOOKING_LIMIT_REACHED") {
          final pendingBookings = result["pendingBookings"] as List?;
          if (pendingBookings != null && pendingBookings.length >= 2) {
            if (mounted) {
              showDialog(
                context: context,
                builder: (context) => BookingLimitDialog(
                  pendingBookings: pendingBookings.cast<Map<String, dynamic>>(),
                ),
              );
            }
            return;
          }
        }
        _showMessage(result?["error"] ?? "Gagal melakukan pemesanan");
        return;
      }

      //* Extract invoice_url from nested `payment` object or root object
      final invoiceUrl =
          result["payment"]?["invoice_url"] ??
          result["payment"]?["invoiceUrl"] ??
          result["invoiceUrl"] ??
          result["invoice_url"];
      if (invoiceUrl == null || invoiceUrl.isEmpty) {
        _showMessage("Tidak ada link pembayaran");
        return;
      }

      AnalyticsService.logPurchase(
        transactionId:
            result["bookingCode"] ?? result["id"]?.toString() ?? "unknown",
        value:
            (result["payment"]?["amount"] as num?)?.toDouble() ??
            serverTotalAmount.toDouble(),
        currency: "IDR",
      );

      //* Navigate to in-app WebView
      final success = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentWebView(paymentUrl: invoiceUrl),
        ),
      );

      //* Show success confirmation if payment completed
      if (success == true && mounted) {
        _showMessage("Pembayaran berhasil! Terima kasih", success: true);
      }
    } catch (e) {
      debugPrint("Payment error: $e");
      _showMessage("Terjadi kesalahan saat melakukan pemesanan");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showTermsAndConditionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TermsAndConditionsModal(
        onAgree: () async {
          Navigator.pop(context);
          await _processPayment();
        },
      ),
    );
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildDashedDivider() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 2.0;
        const dashHeight = 1.0;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.grey.shade300),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildWarningBanner() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9EE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE0B2), width: 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFF39C12),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFFF39C12),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "💡 HARAP DIPERHATIKAN!",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFB95E04),
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFB95E04),
                                height: 1.6,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                const TextSpan(
                                  text:
                                      "Data identitas rombongan dapat diisi nanti pada menu ",
                                ),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE082),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      "Riwayat Pesanan",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFB95E04),
                                      ),
                                    ),
                                  ),
                                ),
                                const TextSpan(
                                  text: " setelah proses pembayaran selesai.",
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
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinationId = widget.trip.destinations.isNotEmpty
        ? widget.trip.destinations.first.id
        : null;
    final pemesan = widget.pemesanData;
    final hasImage =
        widget.trip.images.isNotEmpty &&
        widget.trip.images.first.url.isNotEmpty;

    //* Use calculated trip price instead of widget.totalTripPrice
    final int baseTripPrice = serverTotalAmount;

    //* Calculate discount amount based on type (percentage or fixed)
    final int subtotal = baseTripPrice + _addOnTotal;
    final int discountedTotal = subtotal - serverDiscount;
    final String formattedDate = widget.selectedDate != null
        ? DateFormat('dd/MM/yyyy', 'id_ID').format(widget.selectedDate!.date)
        : '-';

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: const NavBar(title: "Ringkasan Pemesanan"),

      body: _isLoading
          ? const SkeletonOrderSummary()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Rincian Pesanan Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Rincian Pesanan",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: hasImage
                                  ? Image.network(
                                      widget.trip.images.first.url,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.asset(
                                      "assets/empty_image.webp",
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.calendar_today, size: 14),
                                        SizedBox(width: 4),
                                        Text(formattedDate),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${widget.trip.title} ${widget.trip.days} Hari",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    widget.trip.subtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        _buildDashedDivider(),
                        const SizedBox(height: 16),

                        //* Meeting Point
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey.shade100,
                                ),
                                child: const Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Meeting Point",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    (pemesan?["meetingPoint"] ??
                                            (participantList.isNotEmpty
                                                ? participantList
                                                      .first["meetingPoint"]
                                                : null)) ??
                                        "-",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        _buildDashedDivider(),
                        const SizedBox(height: 16),

                        // Jumlah Tiket
                        const Text(
                          "Jumlah Tiket",
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Dewasa (WNI)",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              "${widget.totalOrder}x",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Warning Banner
                        _buildWarningBanner(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  //* Data Pemesan Utama
                  if (pemesan != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Data Pemesan Utama",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.person_outline,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pemesan["name"] ?? "-",
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        pemesan["email"] ?? "-",
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        pemesan["phone"] ?? "-",
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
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
                    const SizedBox(height: 16),
                  ],

                  //* Add On Activities
                  if (widget.repaymentBookingId == null) ...[
                    AddOn(
                      destinationId: destinationId,
                      tripId: widget.trip.id,
                      participantCount: widget.totalOrder,
                      isRepayment: widget.repaymentBookingId != null,
                      onTotalChanged: (int total) {
                        setState(() {
                          _addOnTotal = total;
                        });
                      },
                      onSelectedAddOnsChanged:
                          (List<Map<String, dynamic>> selected) {
                            setState(() {
                              selectedAddOns = selected;
                            });
                            _fetchSummaryPrice();
                          },
                    ),
                    const SizedBox(height: 16),
                  ],

                  //* Pilihan Pembayaran
                  if (widget.repaymentBookingId == null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Pilihan Pembayaran",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Option 1: Full
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _paymentOption = 'full';
                              });
                              _fetchSummaryPrice();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _paymentOption == 'full'
                                      ? Colors.blue
                                      : Colors.grey.shade300,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Radio<String>(
                                      value: 'full',
                                      groupValue: _paymentOption,
                                      onChanged: (val) {
                                        setState(() {
                                          _paymentOption = val!;
                                        });
                                        _fetchSummaryPrice();
                                      },
                                      activeColor: Colors.blue,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              "Bayar Penuh (Lunas)",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              Formatter.formatPrice(
                                                hasServerData
                                                    ? serverTotalAmount
                                                    : discountedTotal,
                                              ),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          "Selesaikan seluruh tagihan sekarang",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (widget.trip.dpEnabled) ...[
                            const SizedBox(height: 12),
                            // Option 2: DP
                            GestureDetector(
                              onTap: dpEligible
                                  ? () {
                                      setState(() {
                                        _paymentOption = 'dp';
                                      });
                                      _fetchSummaryPrice();
                                    }
                                  : null,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: _paymentOption == 'dp'
                                        ? Colors.blue
                                        : Colors.grey.shade300,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  color: dpEligible
                                      ? Colors.white
                                      : const Color(0xFFF8FAFC),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: Radio<String>(
                                            value: 'dp',
                                            groupValue: _paymentOption,
                                            onChanged: dpEligible
                                                ? (val) {
                                                    setState(() {
                                                      _paymentOption = val!;
                                                    });
                                                    _fetchSummaryPrice();
                                                  }
                                                : null,
                                            activeColor: Colors.blue,
                                            fillColor: !dpEligible
                                                ? MaterialStateProperty.resolveWith(
                                                    (states) =>
                                                        Colors.grey.shade300,
                                                  )
                                                : null,
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 2,
                                            ),
                                            child: Text(
                                              "Bayar Bertahap (Cicilan)",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: dpEligible
                                                    ? Colors.black
                                                    : Colors.grey.shade400,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_paymentOption == 'dp' &&
                                        dpEligible) ...[
                                      const SizedBox(height: 16),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 36,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              "Tentukan Nominal DP",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: Color(0xFF334155),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              "Sisa tagihan otomatis jadi pelunasan berikutnya.",
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Container(
                                              height: 48,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: Colors.grey.shade300,
                                                ),
                                                color: Colors.white,
                                              ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 52,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.grey.shade100,
                                                      border: Border(
                                                        right: BorderSide(
                                                          color: Colors
                                                              .grey
                                                              .shade300,
                                                        ),
                                                      ),
                                                      borderRadius:
                                                          const BorderRadius.horizontal(
                                                            left:
                                                                Radius.circular(
                                                                  8,
                                                                ),
                                                          ),
                                                    ),
                                                    child: const Center(
                                                      child: Text(
                                                        "Rp",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: TextField(
                                                      controller:
                                                          _dpAmountController,
                                                      focusNode: _dpFocusNode,
                                                      keyboardType:
                                                          TextInputType.number,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.blue,
                                                      ),
                                                      decoration:
                                                          const InputDecoration(
                                                            border: InputBorder
                                                                .none,
                                                            contentPadding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      16,
                                                                ),
                                                          ),
                                                      onChanged: (val) {
                                                        setState(() {});
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            Divider(
                                              color: Colors.grey.shade200,
                                            ),
                                            const SizedBox(height: 12),
                                            const Text(
                                              "Jadwal Sisa Pembayaran:",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: Color(0xFF334155),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration:
                                                          const BoxDecoration(
                                                            color: Colors.blue,
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    const Text(
                                                      "Tahap 2",
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Color(
                                                          0xFF1E293B,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Builder(
                                                  builder: (context) {
                                                    final textVal =
                                                        _dpAmountController.text
                                                            .replaceAll(
                                                              RegExp(r'[^0-9]'),
                                                              '',
                                                            );
                                                    final int currentDp =
                                                        textVal.isNotEmpty
                                                        ? int.parse(textVal)
                                                        : 0;
                                                    // Use remainingAmount from API when available;
                                                    // fallback to manual calculation
                                                    final int remaining =
                                                        (hasServerData &&
                                                            serverRemainingAmount >
                                                                0)
                                                        ? serverRemainingAmount
                                                        : (hasServerData
                                                                  ? serverDpTotalAmount
                                                                  : discountedTotal) -
                                                              currentDp;
                                                    return Text(
                                                      Formatter.formatPrice(
                                                        remaining < 0
                                                            ? 0
                                                            : remaining,
                                                      ),
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 14,
                                                        color: Color(
                                                          0xFF0F172A,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                    horizontal: 16,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFEF2F2),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFFECACA,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Icon(
                                                    Icons.warning_amber_rounded,
                                                    color: Color(0xFFDC2626),
                                                    size: 20,
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: const [
                                                        Text(
                                                          "Wajib dilunasi maksimal",
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: Color(
                                                              0xFFB91C1C,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(height: 2),
                                                        Text(
                                                          "H-7 Keberangkatan",
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Color(
                                                              0xFFDC2626,
                                                            ),
                                                          ),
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
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (!dpEligible && widget.isPrivateTrip) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFFECACA),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: const [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          color: Color(0xFFDC2626),
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          "Pilihan Cicilan Dikunci",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFB91C1C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    RichText(
                                      text: const TextSpan(
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF991B1B),
                                          height: 1.4,
                                        ),
                                        children: [
                                          TextSpan(
                                            text:
                                                "Pembayaran DP hanya tersedia hingga H-8 sebelum keberangkatan. Mulai ",
                                          ),
                                          TextSpan(
                                            text: "H-7",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFDC2626),
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                ", pembayaran wajib dilakukan secara penuh (lunas).",
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],

                  //* Payment Method
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Metode Pembayaran",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaymentMethod(
                                  totalPrice: _paymentOption == 'dp'
                                      ? serverDpTotalAmount
                                      : discountedTotal,
                                ),
                              ),
                            );

                            if (result != null) {
                              setState(() {
                                selectedPayment = Map<String, String>.from(
                                  result,
                                );
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Image.asset(
                                      selectedPayment?["icon"] ??
                                          "assets/icons/icon_wallet.webp",
                                      height: 20,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      selectedPayment?["name"] ??
                                          "Pilih Metode Pembayaran",
                                    ),
                                  ],
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (!widget.isPrivateTrip &&
                      widget.repaymentBookingId == null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFF2F80ED),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Gunakan promo atau cashback di setiap transaksi. Pilih keuntungan terbaikmu karena keduanya tidak dapat digabungkan dalam satu pembelian.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (_userId != null)
                      CashBackCard(
                        userId: _userId!,
                        selectedVoucherId:
                            _activePromoSource == PromoSource.cashback
                            ? _selectedPromoId
                            : null,
                        onSelected: (CashbackItem? voucher) {
                          setState(() {
                            if (voucher == null) {
                              _clearCashback();
                              return;
                            }

                            // Clear other promo sources
                            _selectedPromo = null;
                            _selectedApplicablePromo = null;

                            _activePromoSource = PromoSource.cashback;
                            _selectedPromoId = voucher.id;
                            _selectedCashback = voucher;

                            // Cashback is ALWAYS fixed amount
                            _voucherDiscountType = DiscountType.fixed;
                            _voucherDiscount = voucher.voucherAmount;
                          });

                          _fetchSummaryPrice();
                        },
                      ),

                    const SizedBox(height: 16),

                    //* Applicable Promo
                    ApplicablePromoCard(
                      tripId: widget.trip.id,
                      date: widget.selectedDate != null
                          ? DateFormat(
                              'yyyy-MM-dd',
                            ).format(widget.selectedDate!.date)
                          : null,
                      participantCount: widget.totalOrder,
                      tripDateId: widget.selectedDate?.id,
                      selectedPromoId: _activePromoSource == PromoSource.code
                          ? _selectedPromoId
                          : (_activePromoSource == PromoSource.applicable
                                ? _selectedPromoId
                                : null),
                      isDisabled:
                          _activePromoSource == PromoSource.cashback &&
                          _selectedCashback != null,
                      isCodePromoDisabled:
                          _activePromoSource == PromoSource.applicable &&
                              _selectedApplicablePromo != null ||
                          _activePromoSource == PromoSource.cashback &&
                              _selectedCashback != null,

                      //* Handle promo from PromoPage
                      onCodePromoSelected: (promo) {
                        setState(() {
                          if (promo == null) {
                            //* Clear all promos
                            _selectedPromo = null;
                            _selectedApplicablePromo = null;
                            _activePromoSource = null;
                            _selectedPromoId = null;
                            _voucherDiscount = 0;
                            _maximumDiscount = null;
                            _voucherDiscountType = DiscountType.fixed;
                            return;
                          }

                          //* CRITICAL: Check if this is a CODE promo or APPLICABLE promo
                          final isCodePromo = promo['_isCodePromo'] == true;

                          if (isCodePromo) {
                            // Code Promo Flow
                            _selectedApplicablePromo = null;
                            _selectedCashback = null;

                            _activePromoSource = PromoSource.code;
                            _selectedPromo = promo;
                            _selectedPromoId = promo['id'] as int?;
                          } else {
                            // Applicable Promo Flow
                            _selectedPromo = null;
                            _selectedCashback = null;

                            _activePromoSource = PromoSource.applicable;
                            _selectedApplicablePromo = promo;
                            _selectedPromoId = promo['id'] as int?;
                          }

                          // Parse discount details (same for both types)
                          final discountMode = promo['discountMode']
                              ?.toString();
                          _voucherDiscountType = discountMode == 'percentage'
                              ? DiscountType.percentage
                              : DiscountType.fixed;
                          _voucherDiscount =
                              (promo['discountValue'] as num?)?.toInt() ?? 0;

                          //* Parse maximumDiscount (can be null, string, or number)
                          final maxDiscount = promo['maximumDiscount'];
                          if (maxDiscount != null) {
                            if (maxDiscount is num) {
                              _maximumDiscount = maxDiscount.toInt();
                            } else if (maxDiscount is String &&
                                maxDiscount.isNotEmpty) {
                              _maximumDiscount = int.tryParse(maxDiscount);
                            } else {
                              _maximumDiscount = null;
                            }
                          } else {
                            _maximumDiscount = null;
                          }
                        });
                        _fetchSummaryPrice();
                      },

                      //* Handle promo selected directly from ApplicablePromoCard list
                      onPromoSelected: (promo) {
                        setState(() {
                          if (promo == null) {
                            _selectedApplicablePromo = null;
                            _activePromoSource = null;
                            _selectedPromoId = null;
                            _voucherDiscount = 0;
                            _maximumDiscount = null;
                            _voucherDiscountType = DiscountType.fixed;
                            return;
                          }

                          //* Clear code promo first
                          _selectedPromo = null;
                          _selectedCashback = null;
                          _activePromoSource = PromoSource.applicable;

                          _selectedApplicablePromo = promo;
                          _selectedPromoId = promo['id'] as int?;

                          final discountMode = promo['discountMode']
                              ?.toString();
                          _voucherDiscountType = discountMode == 'percentage'
                              ? DiscountType.percentage
                              : DiscountType.fixed;
                          _voucherDiscount =
                              (promo['discountValue'] as num?)?.toInt() ?? 0;

                          //* Parse maximumDiscount (can be null, string, or number)
                          final maxDiscount = promo['maximumDiscount'];
                          if (maxDiscount != null) {
                            if (maxDiscount is num) {
                              _maximumDiscount = maxDiscount.toInt();
                            } else if (maxDiscount is String &&
                                maxDiscount.isNotEmpty) {
                              _maximumDiscount = int.tryParse(maxDiscount);
                            } else {
                              _maximumDiscount = null;
                            }
                          } else {
                            _maximumDiscount = null;
                          }
                        });
                        _fetchSummaryPrice();
                      },
                    ),

                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),

      bottomNavigationBar: _isLoadingSummaryPrice
          ? const SkeletonOrderSummaryBottomBar()
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //* Floating Promo Message (appears when promo selected)
                if (_selectedApplicablePromo != null &&
                    _activePromoSource == PromoSource.applicable)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0XFF009F0B), Color(0XFF026FFE)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        //* Icon
                        Image.asset(
                          "assets/icons/icon_banner_promo.png",
                          height: 30,
                        ),

                        const SizedBox(width: 5),

                        //* Message
                        Expanded(
                          child: Text(
                            rewardBannerMessage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                //* Bottom Bar
                OrderSummaryBottomBar(
                  isRepayment: widget.repaymentBookingId != null,
                  title: "Total Harga",
                  buttonPriceDetail: "Detail Harga",
                  promoPrice: null,
                  buttonText: "Bayar Sekarang",
                  isLoadingSummaryPrice: _isLoadingSummaryPrice,
                  summaryPriceData: _summaryPriceData,
                  paymentOption: _paymentOption,
                  onNext: () async {
                    if (_paymentOption == null || _paymentOption!.isEmpty) {
                      _showMessage(
                        "Silakan pilih cara pembayaran terlebih dahulu",
                      );
                      return;
                    }

                    if (_paymentOption == 'dp') {
                      final textVal = _dpAmountController.text.replaceAll(
                        RegExp(r'[^0-9]'),
                        '',
                      );
                      final val = textVal.isEmpty ? 0 : int.parse(textVal);
                      final minDp = widget.trip.dpMinimumAmount ?? 0;
                      final int baseTotal = hasServerData
                          ? serverTotalAmount
                          : discountedTotal;

                      if (val < minDp) {
                        final formattedMin = Formatter.formatPrice(minDp);
                        _showMessage(
                          "Nominal DP tidak boleh kurang dari $formattedMin",
                        );
                        return;
                      }

                      if (val > baseTotal) {
                        final formattedMax = Formatter.formatPrice(baseTotal);
                        _showMessage(
                          "Nominal DP tidak boleh lebih dari $formattedMax",
                        );
                        return;
                      }
                    }

                    //* Continue validation for payment
                    bool hasError = false;

                    if (_showError &&
                        (selectedPayment == null || selectedPayment!.isEmpty)) {
                      _showMessage(
                        "Silakan pilih metode pembayaran terlebih dahulu",
                      );
                    }

                    if (selectedPayment == null || selectedPayment!.isEmpty) {
                      setState(() => _showError = true);
                      hasError = true;
                    } else {
                      setState(() => _showError = false);
                    }

                    if (hasError) return;
                    _showTermsAndConditionsModal(context);
                  },
                  trip: widget.trip,
                  totalPrice: widget.repaymentBookingId != null
                      ? (widget.remainingAmount ?? discountedTotal)
                      : discountedTotal,
                  selectedAddOns: selectedAddOns,
                  totalOrder: widget.totalOrder,
                  voucherDiscount: _voucherDiscount,
                  voucherDiscountType: _voucherDiscountType,
                  maximumDiscount: _maximumDiscount,
                  unitPrice: unitPrice,
                  selectedDate: widget.selectedDate,
                ),
              ],
            ),
    );
  }
}

//* Reusable Widget for Peserta Row
Widget pesertaRow(String name, String phone, String email) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Name
        Expanded(
          flex: 2,
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        // Phone
        Expanded(
          flex: 2,
          child: Text(
            phone,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        // Email
        Expanded(
          flex: 3,
          child: Text(
            email,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    ),
  );
}
