import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/modals/price_detail_modal.dart';

class OrderSummaryBottomBar extends StatelessWidget {
  final String title;
  final String price;
  final String? promoPrice;
  final String paxText;
  final String buttonPriceDetail;
  final String buttonText;
  final VoidCallback onNext;

  const OrderSummaryBottomBar({
    super.key,
    required this.title,
    required this.price,
    this.promoPrice,
    required this.paxText,
    required this.buttonPriceDetail,
    required this.buttonText,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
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
                //* Show strike-through only if promoPrice exists
                if (promoPrice != null) 
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Ink(
                        color: Colors.grey.shade200,
                        child: GestureDetector(
                          child: Row(
                            children: [
                              Text(
                                buttonPriceDetail,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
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
                              builder: (_) => PriceDetailModal(),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                Row(
                  children: [
                    Text(
                      promoPrice ?? price,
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