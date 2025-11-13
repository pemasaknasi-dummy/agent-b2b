import 'dart:convert';

import 'package:flutter/material.dart';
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
          await ApiService.get("/promos/by-user/$userId");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          _vouchers = decoded["data"] ?? decoded;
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
      return const Center(child: Text("Tidak ada voucher tersedia"));
    }

    return ListView.builder(
      itemCount: _vouchers.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final voucher = _vouchers[index];
        final isSelected = _selectedPromoId == voucher["id"];
        final expiryDate = voucher["expiry"] != null
            ? DateTime.tryParse(voucher["expiry"])
            : null;

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 16),
          color: isSelected ? Colors.blue[50] : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  voucher["name"] ?? "Voucher",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(voucher["description"] ?? ""),
                const SizedBox(height: 6),
                if (expiryDate != null)
                  Text(
                    "Berlaku hingga: ${expiryDate.day}/${expiryDate.month}/${expiryDate.year}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _selectVoucher(voucher),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isSelected ? Colors.green : Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(isSelected ? "Terklaim" : "Klaim"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
