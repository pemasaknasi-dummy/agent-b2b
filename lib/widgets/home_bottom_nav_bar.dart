import 'package:flutter/material.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {"label": "Home", "active": "assets/home_active.webp", "inactive": "assets/home_inactive.webp"},
      {"label": "Trip", "active": "assets/trip_active.webp", "inactive": "assets/trip_inactive.webp"},
      {"label": "Promo", "active": "assets/promo_active.webp", "inactive": "assets/promo_inactive.webp"},
      {"label": "Profile", "active": "assets/profile_active.webp", "inactive": "assets/profile_inactive.webp"},
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final isSelected = currentIndex == index;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    //* Blue indicator
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 3,
                      width: isSelected ? 38 : 0,
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Image.asset(
                      isSelected ? items[index]["active"]! : items[index]["inactive"]!,
                      height: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items[index]["label"]!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.blue : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
