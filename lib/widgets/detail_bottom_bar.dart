import 'package:flutter/material.dart';

class DetailBottomBar extends StatelessWidget {
  final String title;
  final String price;
  final String? promoPrice;
  final String paxText;
  final String buttonText;
  final VoidCallback onNext;

  const DetailBottomBar({
    super.key,
    required this.title,
    required this.price,
    this.promoPrice,
    required this.paxText,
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //* Show strike-through only if promoPrice exists
                if (promoPrice != null) Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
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
                  ],
                ),

                Row(
                  children: [
                    Text(
                      promoPrice ?? price, //* show promo if available, else normal price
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
                ),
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