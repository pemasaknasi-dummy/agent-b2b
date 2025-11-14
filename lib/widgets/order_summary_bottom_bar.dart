import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
  });

  @override
  Widget build(BuildContext context) {
    final NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    //* Calculate base price (per pax, consider promo) x totalOrder
    final int perPaxPrice = (trip.promoPrice != null && trip.promoPrice! < trip.price)
        ? trip.promoPrice!
        : trip.price;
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

    //* Discount and final price
    final int subtotal = basePriceTotal + totalAddOnPrice;
    final double discountAmount =
        (voucherDiscount > 0) ? subtotal * (voucherDiscount / 100) : 0;
    final double finalPrice = subtotal - discountAmount;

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
                              voucherDiscount: voucherDiscount,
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