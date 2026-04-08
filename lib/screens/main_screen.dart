import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/pages/homepage.dart';
import 'package:travel_buddies_apps/pages/profilepage.dart';
import 'package:travel_buddies_apps/pages/promopage.dart';
import 'package:travel_buddies_apps/pages/trippage.dart';
import 'package:travel_buddies_apps/widgets/home_bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  final List<Widget> _pages = const [
    HomePage(),
    TripPage(),
    PromoPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _analytics.logScreenView(
        screenName: [
          'Home',
          'Trips',
          'Promo',
          'Profile',
        ][_currentIndex],
      );
    });
  }

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    _analytics.logScreenView(
      screenName: [
        'Home',
        'Trips',
        'Promo',
        'Profile',
      ][index],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

class MainScreenWithTab extends StatelessWidget {
  final int index;

  const MainScreenWithTab({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return MainScreen(initialIndex: index);
  }
}
