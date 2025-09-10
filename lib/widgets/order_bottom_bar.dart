import 'package:flutter/material.dart';

class OrderBottomBar extends StatelessWidget {
  final String priceText;
  final String buttonText;
  final VoidCallback onNext;

  const OrderBottomBar({
    super.key,
    required this.priceText,
    required this.buttonText,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      elevation: 8,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Total Harga",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                priceText,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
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
    );
  }
}