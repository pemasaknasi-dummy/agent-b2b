import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Data model for promo information
class PromoCard {
  final String promoName;
  final Widget title;
  final Widget description;
  final bool isDisabled;
  final VoidCallback? onTap;

  const PromoCard({
    required this.promoName,
    required this.title,
    required this.description,
    this.isDisabled = false,
    this.onTap,
  });
}

/// Slider widget that shows single card or multiple cards with auto-scroll
class FlashPromoSlider extends StatefulWidget {
  final List<PromoCard> promos;

  const FlashPromoSlider({
    super.key,
    required this.promos,
  });

  @override
  State<FlashPromoSlider> createState() => _FlashPromoSliderState();
}

class _FlashPromoSliderState extends State<FlashPromoSlider> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    // If only one promo, show it without slider
    if (widget.promos.length == 1) {
      return FlashPromoCard(
        promoName: widget.promos[0].promoName,
        title: widget.promos[0].title,
        description: widget.promos[0].description,
        isDisabled: widget.promos[0].isDisabled,
        onTap: widget.promos[0].onTap,
      );
    }
 
    // Multiple promos - show slider
    return Column(
      children: [
        SizedBox(
          height: 110, // Adjust based on your card height
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: widget.promos.length,
            itemBuilder: (context, index) {
              final promo = widget.promos[index];
              return FlashPromoCard(
                promoName: promo.promoName,
                title: promo.title,
                description: promo.description,
                isDisabled: promo.isDisabled,
                onTap: promo.onTap,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Dots indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.promos.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? const Color(0xFF25A6DD)
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Single promo card widget (your existing design)
class FlashPromoCard extends StatelessWidget {
  final String promoName;
  final Widget title;
  final Widget description;
  final VoidCallback? onTap;
  final bool isDisabled;
 
  const FlashPromoCard({
    super.key,
    required this.promoName,
    required this.title,
    required this.description,
    this.onTap,
    this.isDisabled = false,
  });
 
  @override
  Widget build(BuildContext context) {
    final bgGradient = isDisabled
        ? const LinearGradient(
            colors: [Color(0xFFF5F5F5), Color(0xFFF5F5F5)],
          )
        : const LinearGradient(
            colors: [Color(0xFFF6F8F8), Color(0xFFE8FCFF)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          );
 
    final borderColor = isDisabled
        ? Colors.grey.shade300
        : const Color(0xFF25A6DD);
 
    final iconBgColor = isDisabled
        ? Colors.grey.shade300
        : Colors.white;
 
    final iconColor = const Color(0xFF25A6DD);
 
    final textColor = isDisabled
        ? Colors.grey.shade600
        : Colors.grey.shade700;
 
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: bgGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Percentage Icon with badge
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: iconBgColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Badge/star shape background
                  Center(
                    child: CustomPaint(
                      size: const Size(65, 65),
                      painter: StarBadgePainter(color: iconBgColor),
                    ),
                  ),
                  // Percentage icon
                  Center(
                    child: Image.asset("assets/icons/icon_promo.png", height: 40),
                  ),
                ],
              ),
            ),
 
            const SizedBox(width: 10),
 
            // Content section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  DefaultTextStyle(
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    child: Text(
                      promoName,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
 
                  const SizedBox(height: 4),
 
                  // Description
                  DefaultTextStyle(
                    style: TextStyle(
                      fontSize: 14,
                      color: textColor,
                      height: 1.4,
                    ),
                    child: description,
                  ),
                ],
              ),
            ),
 
            const SizedBox(width: 12),
 
            // Info icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.info,
                color: iconColor,
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for the star/badge shape behind the percentage icon
class StarBadgePainter extends CustomPainter {
  final Color color;
 
  StarBadgePainter({required this.color});
 
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;
 
    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.6;
    final numPoints = 12;
 
    for (int i = 0; i < numPoints * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (i * math.pi) / numPoints - math.pi / 2;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
 
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
 
    path.close();
    canvas.drawPath(path, paint);
  }
 
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}