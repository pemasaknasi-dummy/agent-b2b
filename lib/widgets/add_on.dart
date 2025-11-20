import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class AddOn extends StatefulWidget {
  final int? destinationId;
  final int participantCount;
  final Function(int)? onTotalChanged;
  final Function(List<Map<String, dynamic>>)? onSelectedAddOnsChanged;

  const AddOn({
    super.key,
    required this.destinationId,
    required this.participantCount,
    this.onTotalChanged,
    this.onSelectedAddOnsChanged,
  });

  @override
  State<AddOn> createState() => _AddOnState();
}

class _AddOnState extends State<AddOn> {
  final NumberFormat _currencyFormatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  bool _isLoading = true;
  List<Map<String, dynamic>> _addOns = [];
  final Map<int, int> _quantities = {};
  List<Map<String, dynamic>> _selectedAddOns = [];

  @override
  void initState() {
    super.initState();
    _fetchAddOns();
  }

  Future<void> _fetchAddOns() async {
    try {
      final response = await ApiService.get("/destinations/${widget.destinationId}");
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data != null) {
        final additions = List<Map<String, dynamic>>.from(data["additionals"] ?? []);
        final addPrices = List<Map<String, dynamic>>.from(data["additional_prices"] ?? []);

        final addOns = additions.map((item) {
          final priceObj = addPrices.firstWhere(
            (p) => p["additionalId"] == item["id"],
            orElse: () => <String, dynamic>{},
          );

          final price = (priceObj["price"] ?? 0) as num;
          final promoPrice = (priceObj["promoPrice"] ?? 0) as num;

          final effectivePromoPrice = (promoPrice == 0) ? price : promoPrice;

          return {
            "id": item["id"] as int,
            "name": item["name"] as String,
            "unit": item["unit"] as String,
            "price": price.toInt(),
            "promoPrice": effectivePromoPrice.toInt(),
          };
        }).toList();

        setState(() {
          _addOns = addOns;
          _isLoading = false;
        });
      } else {
        debugPrint("No data found or invalid response");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching add-ons: $e");
      setState(() => _isLoading = false);
    }
  }

  void _updateTotal() {
    int total = 0;
    final List<Map<String, dynamic>> updatedSelectedAddOns = [];

    for (var addOn in _addOns) {
      final int qty = _quantities[addOn['id']] ?? 0;
      if (qty > 0) {
        final int price = ((addOn['promoPrice'] != null && addOn['promoPrice']! > 0
                ? addOn['promoPrice']
                : addOn['price']) as num)
            .toInt();

        total += qty * price;

        updatedSelectedAddOns.add({
          "id": addOn["id"],
          "name": addOn["name"],
          "price": price,
          "quantity": qty,
        });
      }
    }
    setState(() {
    _selectedAddOns = updatedSelectedAddOns;
  });
    widget.onTotalChanged?.call(total); //* this triggers parent
    widget.onSelectedAddOnsChanged?.call(_selectedAddOns);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_addOns.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          "Tidak ada aktivitas tambahan untuk destinasi ini",
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Lebih hemat dengan tambahan aktivitas",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          for (var addOn in _addOns) _buildAddOnCard(addOn),
        ],
      ),
    );
  }

  Widget _buildAddOnCard(Map<String, dynamic> addOn) {
    final id = addOn['id'];
    final name = addOn['name'];
    final price = addOn['price'];
    final promoPrice = addOn['promoPrice'];
    final unit = addOn['unit'];
    final quantity = _quantities[id] ?? 0;
    final int maxQuantity = widget.participantCount;
    final bool hasLimit = maxQuantity > 0;
    final bool isAtMax = hasLimit && quantity >= maxQuantity;

    final hasDiscount = promoPrice != null && promoPrice < price;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Title
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),

          //* Price Row
          Row(
            children: [
              Text("Mulai dari ", style: TextStyle(color: Colors.grey.shade700)),

              //* If discounted, show promo price first
              Text(
                _currencyFormatter.format(hasDiscount ? promoPrice : price),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text("/$unit",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),

              //* If discounted, show old price with strikethrough
              if (hasDiscount)
                Text(
                  _currencyFormatter.format(price),
                  style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          //* Counter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Jumlah Pesanan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.remove, size: 20),
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(Colors.blue.shade50),
                      ),
                      onPressed: () {
                        if (quantity > 0) {
                          setState(() {
                            _quantities[id] = quantity - 1;
                          });
                          _updateTotal();
                        }
                      },
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "$quantity",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: isAtMax ? Colors.grey.shade300 : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, size: 20),
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                          isAtMax ? Colors.grey.shade300 : Colors.blue.shade50,
                        ),
                      ),
                      onPressed: (hasLimit && quantity >= maxQuantity)
                          ? null
                          : () {
                              setState(() {
                                final newQuantity = quantity + 1;
                                _quantities[id] = newQuantity;
                              });
                              _updateTotal();
                              if (hasLimit && _quantities[id]! >= maxQuantity) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Pesanan sudah maksimal. Jumlah item tidak boleh melebihi jumlah peserta.",
                                    ),
                                  ),
                                );
                              }
                            },
                    ),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}
