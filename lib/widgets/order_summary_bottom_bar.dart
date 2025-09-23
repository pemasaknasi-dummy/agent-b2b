import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/modals/price_detail_modal.dart';

class OrderSummaryBottomBar extends StatelessWidget {
  final String priceTitle;
  final String priceText;
  final String paxText;
  final String buttonPriceDetail;
  final String buttonText;
  final VoidCallback onNext;

  const OrderSummaryBottomBar({
    super.key,
    required this.priceTitle,
    required this.priceText,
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
                Row(
                  children: [
                    Text(
                      priceTitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(width: 4),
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
                    )
                  ],
                ),
                Row(
                  children: [
                    Text(
                      priceText,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      paxText,
                      style: const TextStyle(
                        fontSize: 12,
                      ),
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
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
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