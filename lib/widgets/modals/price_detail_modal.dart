import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/discount_type.dart';
import 'package:travel_buddies_apps/models/trip.dart';

class PriceDetailModal extends StatelessWidget {
  final Trip trip;
  final int totalPrice;
  final int totalOrder;
  final List<Map<String, dynamic>> selectedAddOns;
  final int voucherDiscountValue;
  final DiscountType voucherDiscountType;
  final int? maximumDiscount;
  final int? unitPrice;
  final AvailableDate? selectedDate;
  final Map<String, dynamic>? summaryPriceData;

  const PriceDetailModal({
    super.key,
    required this.trip,
    required this.totalPrice,
    required this.selectedAddOns,
    required this.totalOrder,
    this.voucherDiscountValue = 0,
    this.voucherDiscountType = DiscountType.fixed,
    this.maximumDiscount,
    this.unitPrice,
    this.selectedDate,
    this.summaryPriceData,
  });

  @override
  Widget build(BuildContext context) {
    //* Calculate base price with special price logic
    int perPaxPrice;

    if (unitPrice != null) {
      //* Use provided unit price (already calculated with special price logic)
      perPaxPrice = unitPrice!;
    } else if (selectedDate != null && selectedDate!.price != null && selectedDate!.price! > 0) {
      //* Use special price from selected date
      perPaxPrice = selectedDate!.price!;
    } else if (trip.promoPrice != null && trip.promoPrice! > 0 && trip.promoPrice! < trip.price) {
      //* Use promo price
      perPaxPrice = trip.promoPrice!;
    } else {
      //* Use default price
      perPaxPrice = trip.price;
    }

    final int basePriceTotal = perPaxPrice * totalOrder;

    //* Calculate add-on prices
    final totalAddOnPrice = selectedAddOns.fold<int>(
      0,
      (sum, addOn) {
        final qty = (addOn['quantity'] ?? 0) as int;
        final rawPromo = addOn['promoPrice'];
        final rawPrice = addOn['price'];
        final promoPrice = (rawPromo is num) ? rawPromo : 0;
        final basePrice = (rawPrice is num) ? rawPrice : 0;
        final price = promoPrice > 0 ? promoPrice : basePrice;
        return sum + (price * qty).toInt();
      },
    );

    //* Discount and final price (fixed amount and percentage)
    final int subtotal = basePriceTotal + totalAddOnPrice;

    //* Calculate discount per participant, then multiply by totalOrder
    int discountPerPax = 0;
    int totalDiscountAmount = 0;

    if (voucherDiscountValue > 0) {
      //* Calculate discount per participant (same logic for both promo codes and applicable promos)
      if (voucherDiscountType == DiscountType.percentage) {
        //* Calculate percentage discount per participant
        discountPerPax = (perPaxPrice * voucherDiscountValue / 100).round();
        
        //* Apply maximumDiscount cap per participant if set
        if (maximumDiscount != null && discountPerPax > maximumDiscount!) {
          discountPerPax = maximumDiscount!;
        }
        
        //* Total discount = discount per pax × number of participants
        totalDiscountAmount = discountPerPax * totalOrder;
      } else {
        //* Fixed amount discount per participant (for both promo codes and applicable promos)
        discountPerPax = voucherDiscountValue;
        totalDiscountAmount = discountPerPax * totalOrder;
      }
    }

    // Safety guard: never exceed subtotal (but keep original discountPerPax for display)
    final int originalTotalDiscount = totalDiscountAmount;
    totalDiscountAmount = totalDiscountAmount.clamp(0, subtotal);

    //* Only recalculate per pax discount if total was clamped AND it's a percentage discount
    //* For fixed amount discounts, keep the original per-pax value for display
    if (totalDiscountAmount < originalTotalDiscount && totalOrder > 0) {
      if (voucherDiscountType == DiscountType.percentage) {
        discountPerPax = (totalDiscountAmount / totalOrder).floor();
      }
      //* For fixed amount, keep discountPerPax as is (original value)
    }

    final int finalPrice = subtotal - totalDiscountAmount;

    final bool useApiData = summaryPriceData != null &&
        summaryPriceData!["item_details"] is List;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.47,
      minChildSize: 0.4,
      maxChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //* Header row with close button + title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, size: 26),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Detail Harga",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 12),

                //* Main price box (from API or calculated)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: useApiData
                      ? _buildContentFromSummaryApi(summaryPriceData!)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Harga Open Trip",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    trip.title,
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                                Text(
                                  Formatter.formatPrice(basePriceTotal),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Harga Additional",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (selectedAddOns.isEmpty)
                              const Text(
                                  "Tidak ada aktivitas tambahan yang dipilih.")
                            else
                              Column(
                                children: selectedAddOns.map((item) {
                                  final qty = (item['quantity'] ?? 0) as int;
                                  final rawPromo = item['promoPrice'];
                                  final rawPrice = item['price'];
                                  final promoPrice =
                                      (rawPromo is num) ? rawPromo : 0;
                                  final basePrice =
                                      (rawPrice is num) ? rawPrice : 0;
                                  final price =
                                      promoPrice > 0 ? promoPrice : basePrice;
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 2),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("• ${item['name']} (x$qty)",
                                            style:
                                                const TextStyle(fontSize: 14)),
                                        Text(
                                          Formatter.formatPrice(price * qty),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            if (totalDiscountAmount > 0) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: Colors.green.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Diskon Promo",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.green.shade800,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          voucherDiscountType ==
                                                  DiscountType.percentage
                                              ? "$voucherDiscountValue%"
                                              : "/Pax",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.green.shade700,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${Formatter.formatPrice(discountPerPax)} (x$totalOrder) peserta",
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.green.shade700,
                                          ),
                                        ),
                                        Text(
                                          "- ${Formatter.formatPrice(totalDiscountAmount)}",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.green.shade800,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const Divider(height: 24, thickness: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Total Harga",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  Formatter.formatPrice(finalPrice),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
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
        );
      },
    );
  }

  Widget _buildContentFromSummaryApi(Map<String, dynamic> data) {
    final items = data["item_details"] as List<dynamic>? ?? [];
    final totalAmount = (data["totalAmount"] as num?)?.toInt() ?? 0;
    final discountValue = (data["discountValue"] as num?)?.toInt() ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...items.map<Widget>((e) {
          final map = Map<String, dynamic>.from(e as Map);
          final name = map["name"]?.toString() ?? "-";
          final price = (map["price"] as num?)?.toInt() ?? 0;
          final quantity = (map["quantity"] as num?)?.toInt() ?? 1;
          final lineTotal = price * quantity;
          final isDiscount = price < 0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    quantity > 1 ? "• $name (x$quantity)" : "• $name",
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                Text(
                  isDiscount
                      ? "- ${Formatter.formatPrice(lineTotal.abs())}"
                      : Formatter.formatPrice(lineTotal),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDiscount ? Colors.green.shade700 : null,
                  ),
                ),
              ],
            ),
          );
        }),
        if (discountValue > 0) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total Diskon",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "- ${Formatter.formatPrice(discountValue)}",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
        const Divider(height: 24, thickness: 1),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Total Harga",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              Formatter.formatPrice(totalAmount),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
