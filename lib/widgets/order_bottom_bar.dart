import 'package:flutter/material.dart';

class OrderBottomBar extends StatelessWidget {
  final String priceTitle;
  final String priceText;
  final String paxText;
  final String buttonText;
  final VoidCallback onNext;

  const OrderBottomBar({
    super.key,
    required this.priceTitle,
    required this.priceText,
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
              children: [
                Text(
                  priceTitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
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