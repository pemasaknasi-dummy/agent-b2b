import 'dart:async';
import 'package:flutter/material.dart';

class FlashPromoCard extends StatefulWidget {
  final String title;
  final String description;
  final int initialHours;
  final int initialMinutes;
  final int initialSeconds;
  final VoidCallback? onTap;

  const FlashPromoCard({
    super.key,
    required this.title,
    required this.description,
    this.initialHours = 11,
    this.initialMinutes = 59,
    this.initialSeconds = 0,
    this.onTap,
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
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        // When countdown reaches 0, reset it
        setState(() {
          _remainingSeconds = (widget.initialHours * 3600) +
              (widget.initialMinutes * 60) +
              widget.initialSeconds;
        });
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
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFFD6E0),
              const Color(0xFFFFE5EC),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFF6B9D),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B9D).withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Header with icon, badge, and countdown
            Row(
              children: [
                // Heart Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: Color(0xFFFF1744),
                    size: 27,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF1744),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const Spacer(),
                
                // Countdown Timer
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
            
            // "Yuk buruan!" text
            const Text(
              'Yuk buruan!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF1744),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Description
            Text(
              widget.description,
              style: const TextStyle(
                color: Colors.black87,
                height: 1.4,
              ),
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