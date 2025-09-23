import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/pages/detail_order.dart';
import 'package:travel_buddies_apps/pages/feedback.dart';
import 'package:travel_buddies_apps/pages/forgot_password.dart';
import 'package:travel_buddies_apps/pages/login.dart';
import 'package:travel_buddies_apps/pages/new_password.dart';
import 'package:travel_buddies_apps/pages/order_summary.dart';
import 'package:travel_buddies_apps/pages/otp.dart';
import 'package:travel_buddies_apps/pages/register.dart';
import 'package:travel_buddies_apps/pages/search.dart';
import 'package:travel_buddies_apps/pages/search_results.dart';
import 'package:travel_buddies_apps/screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString("auth_token");

  runApp(TravelBuddiesApp(initialRoute: token != null ? "/" : "login"));
}

class TravelBuddiesApp extends StatelessWidget {
  final String initialRoute;
  const TravelBuddiesApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Buddies Apps',
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      routes: {
        "/" : (_) => MainScreen(),
        "login" : (_) => Login(),
        "register" : (_) => Register(),
        "forgotPassword" : (context) => ForgotPassword(),
        "newPassword" : (context) => NewPassword(),
        "detailTrip" : (context) => DetailTrip(),
        "detailOrder" : (context) => DetailOrder(),
        "orderSummary" : (context) => OrderSummary(),
        "search" : (context) => Search(),
        "searchResults" : (context) => SearchResults(),
        "feedback" : (context) => FeedBack(),
        "otp" : (context) => Otp(),
      },
    );
  }
}