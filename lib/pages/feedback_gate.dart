import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/pages/feedback_gate_screen.dart';
import 'package:travel_buddies_apps/screens/main_screen.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/deep_link_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FeedbackGate extends StatefulWidget {
  const FeedbackGate({super.key});

  @override
  State<FeedbackGate> createState() => _FeedbackGateState();
}

class _FeedbackGateState extends State<FeedbackGate> {
  List<dynamic> _queue = [];

  @override
  void initState() {
    super.initState();
    //* Signal that the feedback gate flow is now active so that any incoming
    //* deep link is stored as pending rather than pushed directly.
    DeepLinkService.isFeedbackFlowActive = true;
    _checkAndRoute();
  }

  Future<void> _checkAndRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    final token = prefs.getString("auth_token");

    // Not logged in → go straight to home
    if (userId == null || (token?.isEmpty ?? true)) {
      _goHome();
      return;
    }

    final List<dynamic> feedback = await ApiService.getAllPendingFeedbacks();

    if (!mounted) return;

    if (feedback.isNotEmpty) {
      _queue = feedback;
      _showNextFeedback(0);
    } else {
      _goHome();
    }
  }

  void _showNextFeedback(int index) {
    if (index >= _queue.length) {
      _goHome();
      return;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final booking = _queue[index];
    final Map<String, dynamic> trip = Map<String, dynamic>.from(booking["trip"]);
    final String title = trip["title"]?.toString() ?? "";
    final String tripType = trip["type"]?.toString() ?? "open"; // default to "open" if missing
    final int bookingId = booking["bookingId"] as int;
    final DateTime date = DateTime.parse(booking["tripDate"]["date"]);

    navigator.pushReplacement(
      MaterialPageRoute(
        builder: (_) => FeedbackGateScreen(
          trip: trip,
          bookingId: bookingId,
          tripTitle: title,
          tripType: tripType,
          date: date,
          // onSubmitted uses captured navigator — no context needed
          onSubmitted: () => _navigateToNext(navigator, index + 1),
        ),
      ),
    );
  }

  // Separate method that only uses the pre-captured navigator, not context
  void _navigateToNext(NavigatorState navigator, int index) {
    if (index >= _queue.length) {
      //* All feedbacks done — check for a pending deep link destination.
      DeepLinkService.isFeedbackFlowActive = false;
      final pendingIdentifier = DeepLinkService.consumePendingDestination();
      if (pendingIdentifier != null) {
        debugPrint("Feedback done, navigating to pending deep link: $pendingIdentifier");
        navigator.pushReplacement(
          MaterialPageRoute(
            builder: (_) => DetailTrip(identifier: pendingIdentifier),
          ),
        );
      } else {
        navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
      return;
    }

    final booking = _queue[index];
    final Map<String, dynamic> trip = Map<String, dynamic>.from(booking["trip"]);
    final String title = trip["title"]?.toString() ?? "";
    final String tripType = trip["type"]?.toString() ?? "open";
    final int bookingId = booking["bookingId"] as int;
    final DateTime date = DateTime.parse(booking["tripDate"]["date"]);

    navigator.pushReplacement(
      MaterialPageRoute(
        builder: (_) => FeedbackGateScreen(
          trip: trip,
          bookingId: bookingId,
          tripTitle: title,
          tripType: tripType,
          date: date,
          onSubmitted: () => _navigateToNext(navigator, index + 1),
        ),
      ),
    );
  }

  void _goHome() {
    if (!mounted) return;
    //* Feedback gate flow is ending — deactivate flag and check for pending deep link.
    DeepLinkService.isFeedbackFlowActive = false;
    final pendingIdentifier = DeepLinkService.consumePendingDestination();
    if (pendingIdentifier != null) {
      debugPrint("No feedback pending, navigating to deep link: $pendingIdentifier");
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DetailTrip(identifier: pendingIdentifier),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xff25A6DD),
      body: Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}