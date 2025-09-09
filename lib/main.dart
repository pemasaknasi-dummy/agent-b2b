import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/pages/homepage.dart';
import 'package:travel_buddies_apps/pages/detail_order.dart';

void main() {
  runApp(const TravelBuddiesApp());
}

class TravelBuddiesApp extends StatelessWidget {
  const TravelBuddiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel Buddies Apps',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      routes: {
        "/" : (context) => HomePage(),
        "detailTrip" : (context) => DetailTrip(),
        "detailOrder" : (context) => DetailOrder(),
      },
    );
  }
}