import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/payment_method.dart';
import 'package:travel_buddies_apps/pages/promopage.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/src/payment_webview.dart';
import 'package:travel_buddies_apps/widgets/add_on.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';
import 'package:travel_buddies_apps/widgets/order_summary_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/participant_data.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/widgets/terms_web_view.dart';
// import 'package:travel_buddies_apps/widgets/voucher_card.dart';

class OrderSummary extends StatefulWidget {
  final Trip trip;
  final AvailableDate? selectedDate;
  final List<Map<String, dynamic>> participants;
  final Map<String, dynamic>? pemesanData;
  final int totalOrder;
  final int totalTripPrice;

  const OrderSummary({
    super.key,
    required this.trip,
    this.selectedDate,
    required this.participants,
    this.pemesanData,
    required this.totalOrder,
    required this.totalTripPrice,
  });

  @override
  State<OrderSummary> createState() => _OrderSummaryState();
}

class _OrderSummaryState extends State<OrderSummary> {
  bool _showError = false;
  bool _isLoading = true;
  bool _agreeTerms = false;
  int? _userId;
  int _addOnTotal = 0;
  int totalOrder = 4;
  int? _selectedVoucherId;
  int _voucherDiscount = 0; //* Fixed amount discount (not percentage)
  Map<String, dynamic>? _selectedPromo;

  Map<String, String>? selectedPayment;
  List<Map<String, dynamic>> selectedAddOns = [];
  List<Map<String, dynamic>> participantList = [];

  int get unitPrice {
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

  int get calculatedTripPrice {
    return unitPrice * widget.totalOrder;
  }

  final List<TextEditingController> pesertaControllers =
    List.generate(4, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    _loadUserId();
    _loadData(); //* simulate API or heavy data
    participantList = List<Map<String, dynamic>>.from(widget.participants);

    if (widget.trip.destinations.isNotEmpty) {
      final dest = widget.trip.destinations.first;
      final allMeetingPoints = dest.destinationMeetingPoints;

      String _formatMeetingPointDisplay(DestinationMeetingPoints mp) {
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
            participant["meetingPoint"] = _formatMeetingPointDisplay(match);
          }
        }
      }
    }
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");

    if (userId == null) {
      debugPrint("No userId found in SharedPreferences!");
    } else {
      debugPrint("Loaded userId: $userId");
    }

    setState(() {
      _userId = userId;
    });
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  void _removePromo() {
    setState(() {
      _selectedPromo = null;
      _selectedVoucherId = null;
      _voucherDiscount = 0;
    });
  }

  Widget _buildAppliedPromoCard() {
    final discount = (_selectedPromo?["discount"] as num?)?.toInt() ?? 0;
    final description = _selectedPromo?["description"]?.toString() ?? "";
    final code = _selectedPromo?["code"]?.toString() ?? "";
    final quota = _selectedPromo?["quota"];
    final quotaText = quota != null ? " ($quota)" : "";

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFE3F2FD), // Light blue
                const Color(0xFFBBDEFB), // Slightly darker blue
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF90CAF9),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              //* Success Icon
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              //* Promo Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Diskon ${Formatter.formatPrice(discount)}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        "$description$quotaText",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      code,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        //* Hapus Promo Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              foregroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.red.shade200),
              ),
              elevation: 0,
            ),
            onPressed: _removePromo,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Hapus Promo",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.close, size: 18, color: Colors.red),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinationId = widget.trip.destinations.isNotEmpty
        ? widget.trip.destinations.first.id
        : null;
    final pemesan = widget.pemesanData;

    //* Use calculated trip price instead of widget.totalTripPrice
    final int baseTripPrice = calculatedTripPrice;

    //* Total after discount (fixed amount, not percentage)
    final int discountAmount = _voucherDiscount;
    final int discountedTotal = (baseTripPrice + _addOnTotal) - discountAmount;

    final String formattedDate = widget.selectedDate != null
        ? DateFormat('dd/MM/yyyy', 'id_ID').format(widget.selectedDate!.date)
        : '-';

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: const  NavBar(title: "Ringkasan Pemesanan"),
      
      body: _isLoading
          ? const SkeletonOrderSummary()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            //* Trip Info Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.trip.images.isNotEmpty
                          ? widget.trip.images.first.url
                          : "https://picsum.photos/200",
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
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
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
            ),

            const SizedBox(height: 16),

            //* Detail Pemesan
            if (pemesan != null)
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
                      "Detail Pemesan",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  pemesan["name"] ?? "-",
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                                Icon(Icons.check_circle_outline, color: Colors.green),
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

            //* Daftar Peserta
            if (participantList.isNotEmpty)
              ParticipantData(participants: participantList),

            const SizedBox(height: 16),

            //* Add On Activities
            AddOn(
              destinationId: destinationId,
              tripId: widget.trip.id,
              participantCount: widget.totalOrder,
              onTotalChanged: (int total) {
                setState(() {
                  _addOnTotal = total;
                });
              },
              onSelectedAddOnsChanged: (List<Map<String, dynamic>> selected) {
                setState(() {
                  selectedAddOns = selected;
                });
              },
            ),

            const SizedBox(height: 16),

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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PaymentMethod()),
                      );

                      if (result != null) {
                        setState(() {
                          selectedPayment = Map<String, String>.from(result);
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                                selectedPayment?["icon"] ?? "assets/icons/icon_wallet.webp", height: 22,
                              ),
                              SizedBox(width: 10),
                              Text(
                                selectedPayment?["name"] ?? "Pilih Metode Pembayaran", style: TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),

                  if (_showError && (selectedPayment == null || selectedPayment!.isEmpty))
                  const Padding(
                    padding: EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      "Silahkan pilih metode pembayaran terlebih dahulu",
                      style: TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            //* Code Promo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Kode Promo",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _selectedPromo == null
                      ? Padding(
                          padding: const EdgeInsets.all(5),
                          child: GestureDetector(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PromoPage(showAppBar: true),
                                ),
                              );

                              if (result != null && result is Map<String, dynamic>) {
                                setState(() {
                                  //* Store the selected promo data
                                  _selectedPromo = result;
                                  //* Apply the selected promo (fixed amount discount)
                                  _voucherDiscount = (result["discount"] as num?)?.toInt() ?? 0;
                                  _selectedVoucherId = result["id"] as int?;
                                });
                              }
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "Temukan tempat liburanmu",
                                style: TextStyle(color: Color(0xff828282), fontSize: 16),
                              ),
                            ),
                          ),
                        )
                      : _buildAppliedPromoCard(),
                ],
              ),
            ),

            const SizedBox(height: 16),

            //* Voucher
            // Container(
            //   padding: const EdgeInsets.all(16),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       const Text(
            //         "Voucher yang pas untukmu",
            //         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            //       ),
            //       const SizedBox(height: 16),
            //       VoucherCard(
            //         onClaimSuccess: (voucher) {
            //           setState(() {
            //             _voucherDiscount = (voucher["discount"] ?? 0) / 100.0;
            //             _selectedVoucherId = voucher["id"];
            //           });
            //         },
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          //* Sticky Terms & Conditions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey, width: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                //* White background checkbox
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Checkbox(
                    value: _agreeTerms,
                    onChanged: (value) {
                      setState(() => _agreeTerms = value ?? false);
                    },
                  ),
                ),

                const SizedBox(width: 6),

                //* Clickable text
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TermsWebView()),
                      );
                    },
                    child: const Text.rich(
                      TextSpan(
                        text: "Saya setuju dengan ",
                        style: TextStyle(fontSize: 14),
                        children: [
                          TextSpan(
                            text: "Syarat & Ketentuan dan Kebijakan Privasi",
                            style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          OrderSummaryBottomBar(
            title: "Total Harga",
            buttonPriceDetail: "Detail Harga",
            promoPrice: null,
            paxText: "/Pax",
            buttonText: "Bayar Sekarang",
            onNext: () async {
              //* Validate Before “Bayar Sekarang” Button
              if (!_agreeTerms) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Harap menyetujui Syarat & Ketentuan sebelum melanjutkan pemesanan"),
                  ),
                );
                return;
              }

              //* Continue validation for payment
              bool hasError = false;

              if (selectedPayment == null || selectedPayment!.isEmpty) {
                setState(() => _showError = true);
                hasError = true;
              } else {
                setState(() => _showError = false);
              }
              
              if (hasError) return;

              try {
                //* Remove 'isPemesan' participant safely without mutating original list
                List<Map<String, dynamic>> participantFinal = [];

                for (var p in widget.participants) {
                  if (p["isPemesan"] == true) {
                    if (widget.pemesanData?["isParticipant"] == true) {
                      participantFinal.add(p); //* pemesan ikut
                    }
                  } else {
                    participantFinal.add(p);   //* peserta lain masuk
                  }
                }

                //* Extract meeting point IDs from participants
                final meetingPointIds = participantFinal
                    .map((p) => p["meetingPointId"])
                    .where((id) => id != null)
                    .toList();

                //* Helper function to normalize dateOfBirth to ISO format (yyyy-MM-dd)
                String? _normalizeDateOfBirth(dynamic dateOfBirth) {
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

                //* Map participants to only include the fields API needs
                final participantForApi = participantFinal.map((p) {
                  final normalizedDateOfBirth = _normalizeDateOfBirth(p["dateOfBirth"]);
                  if (normalizedDateOfBirth == null) {
                    throw Exception("Invalid dateOfBirth for participant: ${p["name"]}");
                  }

                  return {
                    "name": p["name"],
                    "email": p["email"],
                    "phone": p["phone"],
                    "gender": p["gender"],
                    "dateOfBirth": normalizedDateOfBirth,
                    "noKtp": p["noKtp"],
                    "label": p["isPemesan"] == true ? "pic" : "participant",
                  };
                }).toList();

                //* Add Ons
                final addOns = selectedAddOns.map((a) => {
                  "additionalId": a["id"],
                  "quantity": a["quantity"],
                }).toList();

                final payload = {
                  "userId": _userId,
                  "tripDateId": widget.selectedDate?.id,
                  "slots": participantFinal.length,
                  "promoId": _selectedVoucherId,
                  "sourceId": 1, //* 1 for apps
                  "participants": participantForApi,
                  "meetingPoint": meetingPointIds,
                  "additional_order": addOns,
                  "paymentMethod": selectedPayment?["id"],
                };

                print("🛰 Sending booking payload:");
                debugPrint(const JsonEncoder.withIndent('  ').convert(payload));

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Membuat booking...")),
                );

                final result = await ApiService.createBooking(widget.trip.id, payload);

                if (result == null || result["error"] != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result?["error"] ?? "Gagal membuat booking")),
                  );
                  return;
                }

                //* Extract invoice_url from nested `payment` object
                final invoiceUrl = result["payment"]?["invoice_url"];
                if (invoiceUrl == null || invoiceUrl.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Tidak ada link pembayaran")),
                  );
                  return;
                }

                //* Navigate to in-app WebView
                final success = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentWebView(paymentUrl: invoiceUrl),
                  ),
                );

                //* Show success confirmation if payment completed
                if (success == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Pembayaran berhasil! Terima kasih 🙌")),
                  );
                }
              } catch (e) {
                debugPrint("Booking error: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Terjadi kesalahan saat membuat booking")),
                );
              }
            },
            trip: widget.trip,
            totalPrice: discountedTotal,
            selectedAddOns: selectedAddOns,
            totalOrder: widget.totalOrder,
            voucherDiscount: _voucherDiscount,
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