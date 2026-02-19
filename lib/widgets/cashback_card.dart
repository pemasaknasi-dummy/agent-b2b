import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

enum VoucherStatus { available, used, expired }

class CashbackItem {
  final int id;
  final String title;
  final String description;
  final String? image;
  final int voucherAmount;
  final VoucherStatus status;

  CashbackItem({
    required this.id,
    required this.title,
    required this.description,
    required this.voucherAmount,
    required this.status,
    this.image,
  });

  factory CashbackItem.fromJson(Map<String, dynamic> json) {
    final statusString = json['status']?.toString() ?? 'expired';

    return CashbackItem(
      id: json['id'],
      title: json['promo']?['name'] ?? 'Cashback',
      description: json['promo']?['description'] ?? '',
      image: json['promo']?['image'],
      voucherAmount: json['voucherAmount'] ?? 0,
      status: _mapStatus(statusString, json['isExpired']),
    );
  }

  static VoucherStatus _mapStatus(String status, bool? isExpired) {
    if (isExpired == true) return VoucherStatus.expired;

    switch (status) {
      case 'available':
        return VoucherStatus.available;
      case 'used':
        return VoucherStatus.used;
      default:
        return VoucherStatus.expired;
    }
  }
}

class _VoucherCard extends StatelessWidget {
  final CashbackItem voucher;
  final bool isSelected;
  final VoidCallback onTap;

  const _VoucherCard({
    required this.voucher,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable =
        voucher.status == VoucherStatus.available;

    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Opacity(
        opacity: isAvailable ? 1.0 : 0.4,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isAvailable
                  ? Colors.green
                  : Colors.grey.shade300,
              width: 2,
            ),
            color: Colors.white,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: voucher.image != null && voucher.image!.isNotEmpty
                        ? Image.network(
                            voucher.image!,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.local_offer,
                                  color: Colors.grey.shade400,
                                  size: 40,
                                ),
                              );
                            },
                          )
                        : Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.local_offer,
                              color: Colors.grey.shade400,
                              size: 40,
                            ),
                          ),
                  ),

              const SizedBox(width: 20),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      voucher.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Potongan menggunakan cashback sebesar",
                      style: TextStyle(
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Formatter.formatPrice(
                          voucher.voucherAmount),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isAvailable
                        ? Colors.green
                        : Colors.grey,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.green,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CashBackCard extends StatefulWidget {
  final int userId;
  final Function(CashbackItem?)? onSelected;
  final int? selectedId;

  const CashBackCard({
    super.key,
    required this.userId,
    this.onSelected,
    this.selectedId,
  });

  @override
  State<CashBackCard> createState() => _CashBackCardState();
}

class _CashBackCardState extends State<CashBackCard> {
  bool _loading = true;
  bool _useCashback = false;

  List<CashbackItem> vouchers = [];
  int? selectedId;

  @override
  void initState() {
    super.initState();
    selectedId = widget.selectedId;
    _useCashback = selectedId != null;
    _fetchVouchers();
  }

  @override
  void didUpdateWidget(covariant CashBackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId != widget.selectedId) {
      setState(() {
        selectedId = widget.selectedId;
        _useCashback = selectedId != null;
      });
    }
  }

  Future<void> _fetchVouchers() async {
    try {
      setState(() => _loading = true);

      final response =
          await ApiService.get('/promos/vouchers/${widget.userId}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = data['vouchers'] as List<dynamic>?;

        if (list != null) {
          vouchers =
              list.map((e) => CashbackItem.fromJson(e)).toList();
        }
      }
    } catch (e) {
      debugPrint("Voucher fetch error: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _select(CashbackItem item) {
    if (item.status != VoucherStatus.available) return;

    setState(() {
      selectedId = item.id;
    });

    widget.onSelected?.call(item);
  }

  void _clearSelection() {
    setState(() {
      selectedId = null;
      _useCashback = false;
    });

    widget.onSelected?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: const [
            Icon(Icons.card_giftcard, color: Color(0XFFE42A41)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Gunakan Cashback',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      );
    }

    if (vouchers.isEmpty) {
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
              const Icon(Icons.card_giftcard,
                  color: Color(0XFFE42A41)),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Gunakan Cashback',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
              Switch(
                value: _useCashback,
                onChanged: (v) {
                  setState(() {
                    _useCashback = v;
                    if (!v) {
                      _clearSelection();
                    }
                  });
                },
                activeColor: Colors.white,
                activeTrackColor: const Color(0XFF1B75BC),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.grey,
              )
            ],
          ),

          const SizedBox(height: 16),

          if (_useCashback) ...[
            ...vouchers.map(
              (v) => _VoucherCard(
                voucher: v,
                isSelected: selectedId == v.id,
                onTap: () => _select(v),
              ),
            ),

            if (selectedId != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _clearSelection,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: BorderSide(color: Colors.red.shade200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Batalkan Cashback',
                    style: TextStyle(
                        fontWeight: FontWeight.w600),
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