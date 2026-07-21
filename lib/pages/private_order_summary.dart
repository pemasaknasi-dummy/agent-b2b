import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/add_on.dart';
import 'package:travel_buddies_apps/pages/payment_method.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';
import 'package:travel_buddies_apps/widgets/participant_data.dart';
import 'package:travel_buddies_apps/widgets/modals/terms_condition_modal.dart';
import 'package:travel_buddies_apps/src/payment_webview.dart';

class PrivateOrderSummary extends StatefulWidget {
  final int bookingId;
  final int? tripId;
  final int? destinationId;
  final List<Map<String, dynamic>> participants;
  final String? tripImage;
  final String? tripDate;
  final String? tripTitle;
  final String? tripSubtitle;
  final int pricePerPax;

  const PrivateOrderSummary({
    super.key,
    required this.bookingId,
    this.tripId,
    this.destinationId,
    required this.participants,
    this.tripImage,
    this.tripDate,
    this.tripTitle,
    this.tripSubtitle,
    required this.pricePerPax,
  });

  @override
  State<PrivateOrderSummary> createState() => _PrivateOrderSummaryState();
}

class _PrivateOrderSummaryState extends State<PrivateOrderSummary> {
  bool _isSubmitting = false;
  int _addOnTotal = 0;
  List<Map<String, dynamic>> _selectedAddOns = [];
  Map<String, String>? selectedPayment;
  bool _showError = false;

  int _totalDiffAmount = 0;
  bool _isLoadingSummaryPrice = false;

  @override
  void initState() {
    super.initState();
    _fetchSummaryPrice();
  }

  Future<void> _fetchSummaryPrice() async {
    setState(() {
      _isLoadingSummaryPrice = true;
    });

    final addOns = _selectedAddOns
        .map((a) => {'additionalId': a['id'], 'quantity': a['quantity']})
        .toList();

    final body = <String, dynamic>{
      'slots': widget.participants.length,
      'additional_order': addOns,
    };

    final summary = await ApiService.getAddParticipantsSummaryPrice(
      widget.bookingId,
      body,
    );

    if (mounted) {
      setState(() {
        _isLoadingSummaryPrice = false;
        if (summary != null && summary['totalDiffAmount'] != null) {
          _totalDiffAmount = (summary['totalDiffAmount'] as num).toInt();
        } else {
          // Fallback if API fails
          _totalDiffAmount =
              (widget.participants.length * widget.pricePerPax) + _addOnTotal;
        }
      });
    }
  }

  void _showMessage(String message, {bool success = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _processPayment() async {
    if (selectedPayment == null || selectedPayment!.isEmpty) {
      setState(() => _showError = true);
      _showMessage("Silahkan pilih metode pembayaran terlebih dahulu");
      return;
    }
    setState(() => _showError = false);

    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final navigator = Navigator.of(context);

    try {
      String? paymentUrl;

      final participantsList = widget.participants
          .map(
            (p) => {
              'name': p['name'],
              'noKtp': p['noKtp'],
              'dateOfBirth': p['dateOfBirth'],
              'phone': p['phone'],
              'email': p['email'],
              'gender': p['gender'],
              'meetingPointId': p['meetingPointId'],
            },
          )
          .toList();

      final addOns = _selectedAddOns
          .map(
            (a) => {
              'name': a['name'],
              'additionalId': a['id'],
              'quantity': a['quantity'],
              'price': a['price'],
            },
          )
          .toList();

      final body = <String, dynamic>{
        'participants': participantsList,
        'paymentMethod': selectedPayment?['id'],
        if (addOns.isNotEmpty) 'additional_order': addOns,
      };

      final response = await ApiService.post(
        '/bookings/${widget.bookingId}/add-participants',
        body: body,
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode != 200 && response.statusCode != 201) {
        final msg = decoded['message'] ?? 'Gagal menambahkan peserta';
        _showMessage(msg);
        setState(() => _isSubmitting = false);
        return;
      }

      if (decoded["payment"] != null) {
        paymentUrl =
            decoded["payment"]["invoice_url"] ??
            decoded["payment"]["xenditInvoiceUrl"] ??
            decoded["payment"]["invoiceUrl"];
      }

      // Fallbacks in case the API structure is different
      paymentUrl ??=
          decoded["invoice_url"] ??
          decoded["xenditInvoiceUrl"] ??
          decoded["invoiceUrl"];
      paymentUrl ??=
          decoded["data"]?["invoice_url"] ??
          decoded["data"]?["xenditInvoiceUrl"] ??
          decoded["data"]?["invoiceUrl"];
      paymentUrl ??=
          decoded["data"]?["payment"]?["invoice_url"] ??
          decoded["data"]?["payment"]?["xenditInvoiceUrl"] ??
          decoded["data"]?["payment"]?["invoiceUrl"];

      if (mounted) {
        if (paymentUrl != null && paymentUrl.isNotEmpty) {
          final success = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentWebView(paymentUrl: paymentUrl!),
            ),
          );
          if (success == true) {
            _showMessage("Pembayaran berhasil! Terima kasih", success: true);
          }
        } else {
          _showMessage(
            "Link pembayaran tidak ditemukan di respons server",
            success: false,
          );
        }
        
        if (ModalRoute.of(context)?.isActive == true) {
          navigator.pop(); // pop PrivateOrderSummary
          navigator.pop(true); // pop PrivateAddParticipant with true
        }
      }
    } catch (e) {
      _showMessage('Terjadi kesalahan. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showTermsAndConditionsModal(BuildContext context) async {
    final bool? agreed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TermsAndConditionsModal(
        onAgree: () {
          Navigator.pop(context, true);
        },
      ),
    );

    if (agreed == true && mounted) {
      await _processPayment();
    }
  }

  @override
  Widget build(BuildContext context) {
    final int totalPrice = _totalDiffAmount;

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: const NavBar(title: "Ringkasan Pemesanan"),
      body: SingleChildScrollView(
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
                    child: widget.tripImage != null
                        ? Image.network(
                            widget.tripImage!,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imagePlaceholder(),
                          )
                        : _imagePlaceholder(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.tripDate != null &&
                            widget.tripDate!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_today, size: 14),
                                const SizedBox(width: 4),
                                Text(widget.tripDate!),
                              ],
                            ),
                          ),
                        const SizedBox(height: 4),
                        if (widget.tripTitle != null)
                          Text(
                            widget.tripTitle!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        if (widget.tripSubtitle != null)
                          Text(
                            widget.tripSubtitle!,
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

            //* Daftar Peserta
            if (widget.participants.isNotEmpty)
              ParticipantData(participants: widget.participants),

            const SizedBox(height: 16),

            //* Add On Activities
            AddOn(
              destinationId: widget.destinationId,
              tripId: widget.tripId,
              participantCount: widget.participants.length,
              onTotalChanged: (int total) {
                setState(() {
                  _addOnTotal = total;
                });
              },
              onSelectedAddOnsChanged: (List<Map<String, dynamic>> selected) {
                setState(() {
                  _selectedAddOns = selected;
                });
                _fetchSummaryPrice();
              },
            ),

            const SizedBox(height: 16),

            //* Payment Method
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: _showError
                    ? Border.all(color: Colors.red, width: 1)
                    : null,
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
                        MaterialPageRoute(
                          builder: (context) => PaymentMethod(
                            totalPrice: totalPrice,
                          ),
                        ),
                      );

                      if (result != null) {
                        setState(() {
                          selectedPayment = Map<String, String>.from(result);
                          _showError = false;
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
                              const SizedBox(width: 10),
                              Text(
                                selectedPayment?["name"] ??
                                    "Pilih Metode Pembayaran",
                              ),
                            ],
                          ),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(context).padding.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Total Harga',
                  style: TextStyle(fontSize: 12, color: Color(0xFF888888)),
                ),
                const SizedBox(height: 2),
                _isLoadingSummaryPrice
                    ? const Padding(
                        padding: EdgeInsets.only(top: 2.0),
                        child: SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      )
                    : RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: widget.pricePerPax > 0
                                  ? Formatter.formatPrice(totalPrice)
                                  : '-',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
              ],
            ),
            SizedBox(
              width: 160,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _isSubmitting
                    ? null
                    : () {
                        _showTermsAndConditionsModal(context);
                      },
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "Bayar Sekarang",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.image_outlined, color: Colors.grey, size: 32),
    );
  }
}
