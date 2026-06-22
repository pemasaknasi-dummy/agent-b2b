import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class AddOn extends StatefulWidget {
  final int? destinationId;
  final int? tripId;
  final int participantCount;
  final Function(int)? onTotalChanged;
  final Function(List<Map<String, dynamic>>)? onSelectedAddOnsChanged;
  final bool isRepayment;

  const AddOn({
    super.key,
    required this.destinationId,
    this.tripId,
    required this.participantCount,
    this.onTotalChanged,
    this.onSelectedAddOnsChanged,
    this.isRepayment = false,
  });

  @override
  State<AddOn> createState() => _AddOnState();
}

class _AddOnState extends State<AddOn> {
  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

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
      //* Fetch trip data first (contains additionals with isRequired and additionalId)
      final tripResponse = await ApiService.get("/trips/${widget.tripId}");

      if (tripResponse.statusCode != 200) {
        debugPrint("Failed to fetch trip data");
        setState(() => _isLoading = false);
        return;
      }

      final tripData = json.decode(tripResponse.body);

      //* Get additionals array from trip (contains additionalId and isRequired)
      final tripAdditionals = List<Map<String, dynamic>>.from(
        tripData["additionals"] ?? [],
      );

      //* If no additionals in trip, show empty state
      if (tripAdditionals.isEmpty) {
        setState(() {
          _addOns = [];
          _isLoading = false;
        });
        return;
      }

      //* Fetch destination data for additional details (name, unit, prices)
      final destResponse = await ApiService.get(
        "/destinations/${widget.destinationId}",
      );

      if (destResponse.statusCode != 200) {
        debugPrint("Failed to fetch destination data");
        setState(() => _isLoading = false);
        return;
      }

      final destData = json.decode(destResponse.body);

      //* Get additionals from destination (contains id, name, unit)
      final destinationAdditionals = List<Map<String, dynamic>>.from(
        destData["additionals"] ?? [],
      );

      //* Get additional_prices from destination (contains price, promoPrice, additionalId)
      final addPrices = List<Map<String, dynamic>>.from(
        destData["additional_prices"] ?? [],
      );

      //* Combine data: Start with trip additionals, then enrich with destination data
      final List<Map<String, dynamic>> addOns = [];

      for (var tripAddOn in tripAdditionals) {
        final int additionalId = tripAddOn["additionalId"] as int;
        final bool isRequired = tripAddOn["isRequired"] as bool? ?? false;

        if (widget.isRepayment && isRequired) {
          continue;
        }

        //* Find matching additional from destination for name and unit
        final destAddOn = destinationAdditionals.firstWhere(
          (item) => (item["id"] as int) == additionalId,
          orElse: () => <String, dynamic>{},
        );

        //* Skip if destination data not found
        if (destAddOn.isEmpty) {
          debugPrint(
            "Destination data not found for additionalId: $additionalId",
          );
          continue;
        }

        //* Find matching price from destination
        final priceObj = addPrices.firstWhere(
          (p) => (p["additionalId"] as int) == additionalId,
          orElse: () => <String, dynamic>{},
        );

        final num price = (priceObj["price"] ?? 0) as num;
        final num promoPrice = (priceObj["promoPrice"] ?? 0) as num;
        final int effectivePromoPrice = (promoPrice == 0)
            ? price.toInt()
            : promoPrice.toInt();

        //* Add to list with properly typed data
        addOns.add({
          "id": additionalId,
          "name": destAddOn["name"] as String? ?? "Unknown",
          "unit": destAddOn["unit"] as String? ?? "Unit",
          "price": price.toInt(),
          "promoPrice": effectivePromoPrice,
          "isRequired": isRequired,
        });

        //* Initialize required items with quantity = participantCount HERE (inside loop)
        if (isRequired) {
          _quantities[additionalId] = widget.participantCount;
        }
      }

      setState(() {
        _addOns = addOns;
        _isLoading = false;
      });

      //* Trigger initial calculation for required items
      _updateTotal();
    } catch (e) {
      debugPrint("Error fetching add-ons");
      setState(() => _isLoading = false);
    }
  }

  void _updateTotal() {
    int total = 0;
    final List<Map<String, dynamic>> updatedSelectedAddOns = [];

    for (var addOn in _addOns) {
      final int id = addOn['id'] as int;
      final int qty = _quantities[addOn['id']] ?? 0;
      if (qty > 0) {
        final int price =
            ((addOn['promoPrice'] != null && addOn['promoPrice']! > 0
                        ? addOn['promoPrice']
                        : addOn['price'])
                    as num)
                .toInt();

        total += qty * price;

        updatedSelectedAddOns.add({
          "id": id,
          "name": addOn["name"],
          "promoPrice": addOn['promoPrice'],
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
        child: const Text("Tidak ada aktivitas tambahan untuk destinasi ini"),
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
    final isRequired = addOn['isRequired'] ?? false;
    final quantity = _quantities[id] ?? 0;
    final int maxQuantity = widget.participantCount;
    final bool hasLimit = maxQuantity > 0;
    final bool isAtMax = hasLimit && quantity >= maxQuantity;

    final hasDiscount = promoPrice != null && promoPrice < price;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: isRequired ? Colors.orange.shade300 : Colors.grey.shade300,
          width: isRequired ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: isRequired ? Colors.orange.shade50 : Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Title with Required Badge
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              if (isRequired)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0XFFFE5E00),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "WAJIB",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),

          //* Price Row
          Row(
            children: [
              Text(
                "Mulai dari ",
                style: TextStyle(color: Colors.grey.shade700),
              ),

              //* If discounted, show promo price first
              Text(
                _currencyFormatter.format(hasDiscount ? promoPrice : price),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                "/$unit",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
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
              const Text(
                "Jumlah Pesanan",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isRequired
                          ? Colors.grey.shade300
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.remove, size: 20),
                      onPressed: isRequired
                          ? null
                          : () {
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "$quantity",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: (isRequired || isAtMax)
                          ? Colors.grey.shade300
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, size: 20),
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                          isAtMax ? Colors.grey.shade300 : Colors.blue.shade50,
                        ),
                      ),
                      onPressed:
                          (isRequired || (hasLimit && quantity >= maxQuantity))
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
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),

          //* Required message
          if (isRequired)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                "Item ini wajib dibeli untuk setiap peserta",
                style: TextStyle(fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}
