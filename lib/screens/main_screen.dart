import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/pages/homepage.dart';
import 'package:travel_buddies_apps/pages/profilepage.dart';
import 'package:travel_buddies_apps/pages/promopage.dart';
import 'package:travel_buddies_apps/pages/trippage.dart';
import 'package:travel_buddies_apps/widgets/home_bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    TripPage(),
    PromoPage(),
    ProfilePage(),
  ];

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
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
