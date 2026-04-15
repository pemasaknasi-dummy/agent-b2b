import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/pages/feedback.dart';
import 'package:travel_buddies_apps/screens/main_screen.dart';

class FeedbackGateScreen extends StatelessWidget {
  final Map<String, dynamic> trip;
  final int bookingId;
  final String tripTitle;
  final String tripType;
  final DateTime date;
  final VoidCallback onSubmitted;

  const FeedbackGateScreen({
    super.key,
    required this.trip,
    required this.bookingId,
    required this.tripTitle,
    required this.tripType,
    required this.date,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Blocks Android back button — user cannot escape without submitting
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _navigateHome(context);
      },
      child: FeedBack(
        trip: trip,
        bookingId: bookingId,
        tripTitle: tripTitle,
        tripType: tripType,
        date: date,
        // Called after successful submit (inside _showThankYouModal)
        onSubmitted: onSubmitted,
        onClose: () => _navigateHome(context),
      ),
    );
  }

  void _navigateHome(BuildContext context) {
    // Uses the OUTER navigator (above FeedbackGate) to go home
    Navigator.of(context, rootNavigator: true).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }
}