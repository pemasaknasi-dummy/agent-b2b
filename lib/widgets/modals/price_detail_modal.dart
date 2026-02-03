import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
  });

  @override
  Widget build(BuildContext context) {
    final NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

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

    int discountAmount = 0;

    if (voucherDiscountValue > 0) {
      if (voucherDiscountType == DiscountType.percentage) {
        discountAmount = (subtotal * voucherDiscountValue / 100).round();
        //* Apply maximumDiscount cap if set
        if (maximumDiscount != null && discountAmount > maximumDiscount!) {
          discountAmount = maximumDiscount!;
        }
      } else {
        discountAmount = voucherDiscountValue;
      }
    }

    // Safety guard: never exceed subtotal
    discountAmount = discountAmount.clamp(0, subtotal);

    final int finalPrice = subtotal - discountAmount;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      minChildSize: 0.4,
      maxChildSize: 0.9,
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

                //* Main price box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      //* Harga Open Trip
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
                            currencyFormatter.format(basePriceTotal),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      //* Harga Additional
                      const Text(
                        "Harga Additional",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 4),

                      if (selectedAddOns.isEmpty)
                        const Text("Tidak ada aktivitas tambahan yang dipilih.")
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
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("• ${item['name']} (x$qty)",
                                      style: const TextStyle(fontSize: 14)),
                                  Text(
                                    currencyFormatter.format(price * qty),
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),

                      if (discountAmount > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Diskon Promo",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                voucherDiscountType == DiscountType.percentage
                                    ? "- $voucherDiscountValue% (${currencyFormatter.format(discountAmount)})"
                                    : "- ${currencyFormatter.format(discountAmount)}",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const Divider(height: 24, thickness: 1),

                      //* Total Harga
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
                            currencyFormatter.format(finalPrice),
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
}
