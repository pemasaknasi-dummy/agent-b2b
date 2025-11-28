import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/pages/forgot_password.dart';
import 'package:travel_buddies_apps/pages/login.dart';
import 'package:travel_buddies_apps/pages/reset_password.dart';
import 'package:travel_buddies_apps/pages/otp.dart';
import 'package:travel_buddies_apps/pages/register.dart';
import 'package:travel_buddies_apps/pages/search_results.dart';
import 'package:travel_buddies_apps/pages/success_family_community_form.dart';
import 'package:travel_buddies_apps/pages/trippage.dart';
import 'package:travel_buddies_apps/screens/main_screen.dart';
import 'package:travel_buddies_apps/screens/splash_screen.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  await dotenv.load(fileName: ".env");
  await ApiService.initializeAuth();
  await initializeDateFormatting('id_ID', null);

  runApp(const TravelBuddiesApp());
}

class TravelBuddiesApp extends StatelessWidget {
  const TravelBuddiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Buddies Apps',
      debugShowCheckedModeBanner: false,
      initialRoute: "splash",
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      onGenerateRoute: (settings) {
        if (settings.name == "otp") {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => Otp(
              email: args["email"],
              mode: args["mode"], //* can be null
            ),
          );
        }
        if (settings.name == "resetPassword") {
          return MaterialPageRoute(
            settings: settings, //* Pass settings so arguments are accessible via ModalRoute
            builder: (_) => ResetPassword(),
          );
        }
        switch (settings.name) {
          case "splash":
            return MaterialPageRoute(builder: (_) => SplashScreen());
          case "/":
            return MaterialPageRoute(builder: (_) => MainScreen());
          case "login":
            return MaterialPageRoute(builder: (_) => Login());
          case "register":
            return MaterialPageRoute(builder: (_) => Register());
          case "forgotPassword":
            return MaterialPageRoute(builder: (_) => ForgotPassword());
          case "searchResults":
            return MaterialPageRoute(builder: (_) => SearchResults());
          case "historyOrder":
            return MaterialPageRoute(builder: (_) => TripPage());
          case "successFormFamilyCommunity":
            return MaterialPageRoute(builder: (_) => SuccessFamilyCommunityForm());

          case "detailTrip":
            final tripId = settings.arguments as int?;
            if (tripId == null) {
              return MaterialPageRoute(builder: (_) => Scaffold(
                body: Center(child: Text("No Trip ID provided")),
              ));
            }
            return MaterialPageRoute(builder: (_) => DetailTrip(tripId: tripId));
        }
        return null;
      },
    );
  }
}