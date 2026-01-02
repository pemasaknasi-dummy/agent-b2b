import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class VoucherCard extends StatefulWidget {
  final Function(Map<String, dynamic> voucher)? onClaimSuccess;

  const VoucherCard({
    super.key,
    this.onClaimSuccess
  });

  @override
  State<VoucherCard> createState() => _VoucherCardState();
}

class _VoucherCardState extends State<VoucherCard> {
  List<dynamic> _vouchers = [];
  bool _isLoading = false;
  int? _selectedPromoId;
  
  get rupiahFormatter => null;

  @override
  void initState() {
    super.initState();
    _fetchVoucher();
  }

  Future<void> _fetchVoucher() async {
    try {
      setState(() => _isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("userId");

      if (userId == null) return;

      final response =
          await ApiService.get("/promos/by-user/$userId?type=new-client");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> vouchers = [];

        if (decoded is List) {
          vouchers = decoded;
        } else if (decoded is Map<String, dynamic>) {
          final data = decoded["data"];
          if (data is List) {
            vouchers = data;
          } else if (data is Map<String, dynamic>) {
            final items = data["items"];
            if (items is List) {
              vouchers = items;
            }
          }

          //* Fallback when API returns a single voucher object
          if (vouchers.isEmpty && decoded.containsKey("id")) {
            vouchers = [decoded];
          }
        }

        final usableVouchers = vouchers.where((voucher) {
          final isUsable = voucher["isUsable"];
          if (isUsable is bool) return isUsable;
          if (isUsable is num) return isUsable != 0;
          return true;
        }).toList();

        setState(() {
          _vouchers = usableVouchers;
        });
      }
    } catch (e) {
      debugPrint("Error fetching vouchers: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _selectVoucher(Map<String, dynamic> voucher) {
    final promoId = voucher["id"];
    setState(() => _selectedPromoId = promoId);

    //* Pass back to parent (no API call)
    widget.onClaimSuccess?.call(voucher);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Voucher '${voucher["name"]}' dipilih")),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_vouchers.isEmpty) {
      return Container(
        width: double.infinity,
        child: const Text("Tidak ada voucher yang tersedia"),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        ...List.generate(_vouchers.length, (index) {
          final voucher = _vouchers[index];
          final isSelected = _selectedPromoId == voucher["id"];
          final expiryDate = voucher["expiry"] != null
              ? DateTime.tryParse(voucher["expiry"])
              : null;
          
          String formatRupiah(num value) {
            final formatter = NumberFormat.currency(
              locale: 'id_ID',
              symbol: 'Rp ',
              decimalDigits: 0,
            );
            return formatter.format(value);
          }
          final discount = voucher["discount"];
          final discountLabel = (discount is num && discount > 0)
              ? formatRupiah(discount)
              : null;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/card_promo.webp"),
                        fit: BoxFit.cover,
                      ),
                    ),
                    height: 170,
                  ),
                  Container(
                    height: 170,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.white.withOpacity(0.92),
                          Colors.lightBlueAccent.withOpacity(0.65),
                        ],
                      ),
                      border: Border.all(
                        color: isSelected
                            ? Colors.grey.shade300
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (discountLabel != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "Diskon $discountLabel",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blueAccent,
                                    ),
                                  ),
                                ),
                              Text(
                                voucher["name"] ?? "Voucher",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                voucher["description"] ??
                                    "Gunakan sekarang untuk perjalanan seru!",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (expiryDate != null)
                                Text(
                                  "Berlaku hingga: ${expiryDate.day}/${expiryDate.month}/${expiryDate.year}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  "Syarat dan ketentuan",
                                  style: TextStyle(
                                    fontSize: 13,
                                    decoration: TextDecoration.underline,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => _selectVoucher(voucher),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSelected
                                ? Colors.grey.shade400
                                : const Color(0xFFFFC107),
                            foregroundColor: Colors.black87,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isSelected ? "Terklaim" : "Klaim",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
