import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

enum CashbackStatus { available, unavailable }

class CashbackItem {
  final int id;
  final String title;
  final String description;
  final String? image;
  final CashbackStatus status;
  final String discountMode;
  final int discountValue;
  final int? maximumDiscount;

  CashbackItem({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    required this.status,
    required this.discountMode,
    required this.discountValue,
    this.maximumDiscount,
  });

  factory CashbackItem.fromJson(Map<String, dynamic> json) {
    return CashbackItem(
      id: json['id'] as int,
      title: json['name'] ?? 'Cashback',
      description: json['description'] ?? '',
      image: json['image']?.toString(),
      status: _parseStatus(json),
      discountMode: json['discountMode']?.toString() ?? 'fix-amount',
      discountValue: (json['discountValue'] as num?)?.toInt() ?? 0,
      maximumDiscount: _parseMaxDiscount(json['maximumDiscount']),
    );
  }

  static CashbackStatus _parseStatus(Map<String, dynamic> json) {
    final isApplicable = json['isApplicable'] ?? false;
    
    if (isApplicable) {
      return CashbackStatus.available;
    } else {
      return CashbackStatus.unavailable;
    }
  }

  static int? _parseMaxDiscount(dynamic maxDiscount) {
    if (maxDiscount == null) return null;
    if (maxDiscount is num) return maxDiscount.toInt();
    if (maxDiscount is String && maxDiscount.isNotEmpty) {
      return int.tryParse(maxDiscount);
    }
    return null;
  }
}

class CashBackCard extends StatefulWidget {
  final int tripId;
  final String? date;
  final int participantCount;
  final Function(Map<String, dynamic>? cashback)? onCashbackSelected;
  final int? selectedCashbackId;

  const CashBackCard({
    super.key,
    required this.tripId,
    this.date,
    required this.participantCount,
    this.onCashbackSelected,
    this.selectedCashbackId,
  });

  @override
  State<CashBackCard> createState() => _CashBackCardState();
}

class _CashBackCardState extends State<CashBackCard> {
  bool useCashback = false;
  int? selectedCashbackId;
  bool _isLoading = true;
  List<CashbackItem> cashbacks = [];

  @override
  void initState() {
    super.initState();
    selectedCashbackId = widget.selectedCashbackId;
    if (selectedCashbackId != null) {
      useCashback = true;
    }
    _fetchCashbackVouchers();
  }

  @override
  void didUpdateWidget(covariant CashBackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCashbackId != widget.selectedCashbackId) {
      setState(() {
        selectedCashbackId = widget.selectedCashbackId;
        useCashback = selectedCashbackId != null;
      });
    }
  }

  Future<void> _fetchCashbackVouchers() async {
    if (widget.date == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      setState(() => _isLoading = true);

      final params = {
        'tripId': widget.tripId.toString(),
        'date': widget.date!,
        'participantCount': widget.participantCount.toString(),
      };

      final queryString = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get('/promos/applicable?$queryString');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final promos = data['promos'] as List<dynamic>?;

        if (promos != null) {
          setState(() {
            //* Filter only cashback_voucher promos
            cashbacks = promos
                .where((p) => p['rewardType'] == 'cashback_voucher')
                .map((p) => CashbackItem.fromJson(p))
                .toList();
          });
        }
      } else {
        debugPrint('Failed to fetch cashback vouchers: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching cashback vouchers: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _selectCashback(CashbackItem? cashback) {
    setState(() {
      if (cashback == null) {
        selectedCashbackId = null;
        useCashback = false;
      } else {
        selectedCashbackId = cashback.id;
      }
    });

    if (cashback != null) {
      widget.onCashbackSelected?.call({
        'id': cashback.id,
        'name': cashback.title,
        'description': cashback.description,
        'discountValue': cashback.discountValue,
        'discountMode': cashback.discountMode,
        'rewardType': 'cashback_voucher',
      });
    } else {
      widget.onCashbackSelected?.call(null);
    }
  }

  Color _getStatusColor(CashbackStatus status) {
    switch (status) {
      case CashbackStatus.available:
        return Colors.green;
      case CashbackStatus.unavailable:
        return Colors.red;
    }
  }

  String _getStatusText(CashbackStatus status) {
    switch (status) {
      case CashbackStatus.available:
        return 'Tersedia';
      case CashbackStatus.unavailable:
        return 'Tidak Berlaku';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.card_giftcard, color: const Color(0XFFFE5E00)),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Gunakan Cashback',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      );
    }

    //* Don't show the card if there are no cashback vouchers
    if (cashbacks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.card_giftcard, color: const Color(0XFFFE5E00)),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Gunakan Cashback',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              Switch(
                value: useCashback,
                onChanged: (v) {
                  setState(() {
                    useCashback = v;
                    if (!v) {
                      selectedCashbackId = null;
                      _selectCashback(null);
                    }
                  });
                },
                activeColor: Colors.white,
                activeTrackColor: Color(0XFF1B75BC),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.grey,
              )
            ],
          ),
          if (useCashback) ...[
            const Divider(),
            ...cashbacks.map((cb) {
              final isSelected = selectedCashbackId == cb.id;
              final isAvailable = cb.status == CashbackStatus.available;

              return GestureDetector(
                onTap: isAvailable ? () => _selectCashback(cb) : null,
                child: Opacity(
                  opacity: isAvailable ? 1.0 : 0.4,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0XFFFE5E00)
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      color: isSelected
                          ? const Color(0XFFFE5E00).withOpacity(0.05)
                          : Colors.white,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: const Color(0XFFFE5E00),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cb.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(cb.status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: _getStatusColor(cb.status),
                                  ),
                                ),
                                child: Text(
                                  _getStatusText(cb.status),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _getStatusColor(cb.status),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [

                            // Show price ONLY if NOT percentage
                            if (cb.discountMode != 'percentage')
                              Text(
                                Formatter.formatPrice(cb.discountValue),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                            // Show percentage ONLY if percentage mode
                            if (cb.discountMode == 'percentage')
                              Text(
                                '${cb.discountValue}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                            // Show max discount if percentage and has cap
                            if (cb.discountMode == 'percentage' && cb.maximumDiscount != null)
                              Text(
                                'Maks ${Formatter.formatPrice(cb.maximumDiscount!)}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            //* Cancel button if cashback is selected
            if (selectedCashbackId != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      selectedCashbackId = null;
                      useCashback = false;
                    });
                    _selectCashback(null);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: BorderSide(color: Colors.red.shade200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Batalkan Cashback',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ]
        ],
      ),
    );
  }
}