import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/models/discount_type.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/widgets/modals/price_detail_modal.dart';

class OrderSummaryBottomBar extends StatelessWidget {
  final String title;
  final String? promoPrice;
  final String paxText;
  final String buttonPriceDetail;
  final String buttonText;
  final VoidCallback onNext;
  final Trip trip;
  final int totalPrice;
  final int totalOrder;
  final List<Map<String, dynamic>> selectedAddOns;
  final int voucherDiscount;
  final DiscountType voucherDiscountType;
  final int? maximumDiscount;
  final int? unitPrice;
  final AvailableDate? selectedDate;

  const OrderSummaryBottomBar({
    super.key,
    required this.title,
    this.promoPrice,
    required this.paxText,
    required this.buttonPriceDetail,
    required this.buttonText,
    required this.onNext,
    required this.trip,
    required this.totalPrice,
    required this.totalOrder,
    required this.selectedAddOns,
    this.voucherDiscount = 0,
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

    //* Calculate add-on total
    final int totalAddOnPrice = selectedAddOns.fold<int>(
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

    //* Discount and final price (percentage or fixed amount)
    final int subtotal = basePriceTotal + totalAddOnPrice;
    
    int discountAmount = 0;
    if (voucherDiscount > 0) {
      if (voucherDiscountType == DiscountType.percentage) {
        discountAmount = (subtotal * voucherDiscount / 100).round();
        //* Apply maximumDiscount cap if set
        if (maximumDiscount != null && discountAmount > maximumDiscount!) {
          discountAmount = maximumDiscount!;
        }
      } else {
        discountAmount = voucherDiscount;
      }
    }
    
    // Safety guard: never exceed subtotal
    discountAmount = discountAmount.clamp(0, subtotal);
    
    final int finalPrice = subtotal - discountAmount;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey, width: 0.5),
        ),
      ),
      child: BottomAppBar(
        elevation: 8,
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Ink(
                      color: Colors.grey.shade200,
                      child: GestureDetector(
                        child: Row(
                          children: [
                            Text(
                              buttonPriceDetail,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_drop_down, size: 15)
                          ],
                        ),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => PriceDetailModal(
                              trip: trip,
                              totalPrice: totalPrice,
                              selectedAddOns: selectedAddOns,
                              totalOrder: totalOrder,
                              voucherDiscountValue: voucherDiscount,
                              voucherDiscountType: voucherDiscountType,
                              maximumDiscount: maximumDiscount,
                              unitPrice: perPaxPrice,
                              selectedDate: selectedDate,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Text(
                      currencyFormatter.format(finalPrice),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      paxText,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                )
              ],
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
              ),
              onPressed: onNext,
              child: Text(buttonText),
            )
          ],
        ),
      ),
    );
  }
}