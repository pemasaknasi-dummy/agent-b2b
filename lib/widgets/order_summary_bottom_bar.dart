import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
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
  final bool isLoadingSummaryPrice;
  final Map<String, dynamic>? summaryPriceData;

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
    this.isLoadingSummaryPrice = false,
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
    
    int discountPerPax = 0;
    int totalDiscountAmount = 0;

    if (voucherDiscount > 0) {
      //* Calculate discount per participant (same logic for both promo codes and applicable promos)
      if (voucherDiscountType == DiscountType.percentage) {
        // Calculate per participant
        discountPerPax = (perPaxPrice * voucherDiscount / 100).round();
        
        // Apply maximum cap per participant
        if (maximumDiscount != null && discountPerPax > maximumDiscount!) {
          discountPerPax = maximumDiscount!;
        }
        
        // Total = per pax × participants
        totalDiscountAmount = discountPerPax * totalOrder;
      } else {
        //* Fixed amount discount per participant (for both promo codes and applicable promos)
        discountPerPax = voucherDiscount;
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

    //* Use API total when available, otherwise fallback to calculated finalPrice
    final int displayPrice = (summaryPriceData != null &&
            summaryPriceData!["totalAmount"] != null)
        ? (summaryPriceData!["totalAmount"] as num).toInt()
        : finalPrice;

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
                              summaryPriceData: summaryPriceData,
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
                      Formatter.formatPrice(displayPrice),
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