import 'dart:async';
import 'package:flutter/material.dart';

class FlashPromoCard extends StatefulWidget {
  final String promoName;
  final Widget title;
  final Widget description;
  final int initialHours;
  final int initialMinutes;
  final int initialSeconds;
  final VoidCallback? onTap;
  final bool isDisabled;

  const FlashPromoCard({
    super.key,
    required this.promoName,
    required this.title,
    required this.description,
    this.initialHours = 11,
    this.initialMinutes = 59,
    this.initialSeconds = 0,
    this.onTap,
    this.isDisabled = false,
  });

@override
  State<FlashPromoCard> createState() => _FlashPromoCardState();
}

class _FlashPromoCardState extends State<FlashPromoCard> {
  Timer? _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();

    // Reset countdown to initial values every time widget is created
    _remainingSeconds = (widget.initialHours * 3600) +
        (widget.initialMinutes * 60) +
        widget.initialSeconds;

    // Only start countdown if promo is active
    if (!widget.isDisabled) {
      _startCountdown();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    if (widget.isDisabled) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  String get _hours {
    final hours = _remainingSeconds ~/ 3600;
    return hours.toString().padLeft(2, '0');
  }

  String get _minutes {
    final minutes = (_remainingSeconds % 3600) ~/ 60;
    return minutes.toString().padLeft(2, '0');
  }

  String get _seconds {
    final seconds = _remainingSeconds % 60;
    return seconds.toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    final bgGradient = widget.isDisabled
        ? const LinearGradient(
            colors: [Color(0xFFE0E0E0), Color(0xFFF5F5F5)],
          )
        : const LinearGradient(
            colors: [Color(0xFFFFD6E0), Color(0xFFFFE5EC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final borderColor =
        widget.isDisabled ? Colors.grey : const Color(0xFFFF6B9D);

    final badgeColor =
        widget.isDisabled ? Colors.grey : const Color(0xFFFF1744);

    final iconColor =
        widget.isDisabled ? Colors.grey : const Color(0xFFFF1744);

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: bgGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Header with icon, badge, and countdown
            Row(
              children: [
                // Heart Icon
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.favorite,
                    color: iconColor,
                    size: 23,
                  ),
                ),
                
                const SizedBox(width: 6),
                
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    widget.promoName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const Spacer(),
                
                // Countdown Timer
                if (!widget.isDisabled)
                  Row(
                    children: [
                      _buildTimeBox(_hours),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          ':',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      _buildTimeBox(_minutes),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          ':',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      _buildTimeBox(_seconds),
                    ],
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Title
            DefaultTextStyle(
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: widget.isDisabled ? Colors.black54 : const Color(0xFFFF1744),
              ),
              child: widget.title,
            ),
            
            // Description
            DefaultTextStyle(
              style: const TextStyle(
                color: Colors.black87,
                height: 1.4,
              ),
              child: widget.description,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeBox(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        time,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}