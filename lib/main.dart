import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:firebase_app_installations/firebase_app_installations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:travel_buddies_apps/firebase_options.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/pages/edit_profile.dart';
import 'package:travel_buddies_apps/pages/forgot_password.dart';
import 'package:travel_buddies_apps/pages/login.dart';
import 'package:travel_buddies_apps/pages/reset_password.dart';
import 'package:travel_buddies_apps/pages/otp.dart';
import 'package:travel_buddies_apps/pages/register.dart';
import 'package:travel_buddies_apps/pages/search_results.dart';
import 'package:travel_buddies_apps/pages/private_trip.dart';
import 'package:travel_buddies_apps/screens/main_screen.dart';
import 'package:travel_buddies_apps/screens/splash_screen.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/notification_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

//* Add global navigator key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
final FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(
  analytics: analytics,
);

void main() async {
  // Catch all errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exception}');
    debugPrint('Stack trace: ${details.stack}');
  };

  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Your existing initialization code
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await dotenv.load(fileName: ".env");
      await ApiService.initializeAuth();
      await initializeDateFormatting('id_ID', null);

      //* Initialise Firebase
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } catch (e) {
        debugPrint("Error initializing Firebase");
      }

      await getFID();

      //* Register the background handler BEFORE the app starts
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      //* Initialise notification service
      NotificationService.instance.setNavigatorKey(navigatorKey);
      await NotificationService.instance.initialize();

      AnalyticsService.logAppOpen();

      runApp(const TravelBuddiesApp());

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setupDynamicLinks();
      });
    },
    (error, stack) {
      debugPrint('Uncaught error: $error');
      debugPrint('Stack trace: $stack');
    },
  );
}

Future<void> getFID() async {
  try {
    final String fid = await FirebaseInstallations.instance.getId();
    debugPrint("Firebase Installation ID: $fid");
  } catch (e) {
    debugPrint("Error getting Firebase Installation ID: $e");
  }
}

//* Dee Links
AppLinks? _appLinks;

//* Track the initial link to prevent double processing
Uri? _initialLinkHandled;

//* Store pending URI and retry count
Uri? _pendingUri;
int _retryCount = 0;
const int _maxRetries = 50; //* Max 5 seconds (50 * 100ms)

//* Setup dynamic links after app is initialized
void _setupDynamicLinks() {
  _appLinks ??= AppLinks();
  //* Handle initial dynamic link when app is launched
  _handleInitialDynamicLink();

  //* Listen for deep links while the app is running
  _listenForDynamicLinks();
}

//* Handle initial deep link when app is launched
Future<void> _handleInitialDynamicLink() async {
  try {
    final uri = await _appLinks?.getInitialLink();

    if (uri != null) {
      debugPrint("Initial deep link received: $uri");

      //* Mark this URI so the stream listener won't process it again
      _initialLinkHandled = uri;

      await FirebaseAuth.instance.authStateChanges().first;

      //* Additional delay to allow the UI to rebuild after auth settles
      await Future.delayed(const Duration(milliseconds: 800));

      _retryCount = 0;
      _waitForNavigatorAndProcess(uri);
    }
  } catch (e) {
    debugPrint("Error handling initial deep link");
  }
}

//* Wait for navigator to be ready then process deep link
void _waitForNavigatorAndProcess(Uri uri) {
  _pendingUri = uri;
  //* Check if navigator is ready, if not wait and retry
  if (navigatorKey.currentState != null) {
    _processDeepLink(_pendingUri!);
    _pendingUri = null;
    _retryCount = 0;
  } else if (_retryCount < _maxRetries) {
    _retryCount++;
    //* Retry after a short delay
    Future.delayed(const Duration(milliseconds: 100), () {
      _waitForNavigatorAndProcess(uri);
    });
  } else {
    debugPrint("Navigator not ready after max retries, dropping deep link");
    _pendingUri = null;
    _retryCount = 0;
  }
}

//* Listen for deep links while the app is running
void _listenForDynamicLinks() {
  _appLinks?.uriLinkStream.listen(
    (uri) {
      //* Skip if this is the same URI already handled by getInitialLink
      if (_initialLinkHandled != null &&
          uri.toString() == _initialLinkHandled.toString()) {
        debugPrint(
          "Skipping duplicate deep link (already handled as initial link): $uri",
        );
        _initialLinkHandled = null;
        return;
      }
      _processDeepLink(uri);
    },
    onError: (error) {
      debugPrint("Deep Link Failed: $error");
    },
  );
}

//* Route Handler
void _processDeepLink(Uri link) {
  if (link.path.contains('smart_link_redirect.html')) {
    final pathParam = link.queryParameters['path'];
    if (pathParam != null) {
      debugPrint("Smart link detected, extracting path: $pathParam");
      final innerUri = Uri.parse(
        'travelbuddies://${pathParam.replaceFirst('/', '')}',
      );
      return _processDeepLink(innerUri);
    }
    debugPrint("Smart link detected but no path parameter found");
    return;
  }

  String? tripIdentifier;

  //* Handle custom scheme: travelbuddies://trip/<id-or-slug>
  if (link.scheme == "travelbuddies" && link.host == "trip") {
    if (link.pathSegments.isNotEmpty) {
      tripIdentifier = link.pathSegments.first;
    } else if (link.path.isNotEmpty) {
      tripIdentifier = link.path.replaceFirst('/', '');
    }
  }
  //* Handle HTTPS/Universal link: https://travelbuddies.co.id/trip/<id-or-slug>
  else if (link.scheme == "https" &&
      link.host.contains("travelbuddies.co.id")) {
    if (link.pathSegments.length >= 2 && link.pathSegments[0] == "trip") {
      tripIdentifier = link.pathSegments[1];
    }
  }

  if (tripIdentifier == null || tripIdentifier.isEmpty) {
    debugPrint("Could not extract trip identifier from link: $link");
    return;
  }

  _openTripFromIdentifier(tripIdentifier);
}

Future<void> _openTripFromIdentifier(String identifier) async {
  debugPrint("Navigating to trip detail with identifier: $identifier");

  if (navigatorKey.currentState != null && navigatorKey.currentState!.mounted) {
    navigatorKey.currentState!.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: "detailTrip"),
        builder: (_) => DetailTrip(identifier: identifier),
      ),
    );
  } else {
    debugPrint("Navigator not available for navigation");
  }
}

class TravelBuddiesApp extends StatelessWidget {
  const TravelBuddiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,

      navigatorObservers: [observer],
      title: 'Travel Buddies Apps',
      debugShowCheckedModeBanner: false,
      initialRoute: "splash",
      home: const AuthWrapper(),
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      onGenerateRoute: (settings) {
        if (settings.name == "otp") {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            settings: RouteSettings(name: "otp"),
            builder: (_) => Otp(
              email: args["email"],
              registrationToken: args["registrationToken"],
              mode: args["mode"], //* can be null
            ),
          );
        }
        if (settings.name == "resetPassword") {
          return MaterialPageRoute(
            settings: RouteSettings(name: "resetPassword"),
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
            return MaterialPageRoute(
              builder: (_) => MainScreen(initialIndex: 1),
            );
          case "privateTrip":
            return MaterialPageRoute(builder: (_) => PrivateTrip());
          case "editProfile":
            return MaterialPageRoute(builder: (_) => EditProfile());

          case "detailTrip":
            final tripId = settings.arguments as int?;
            if (tripId == null) {
              return MaterialPageRoute(
                builder: (_) =>
                    Scaffold(body: Center(child: Text("No Trip ID provided"))),
              );
            }
            return MaterialPageRoute(
              builder: (_) => DetailTrip(tripId: tripId),
            );
        }
        return null;
      },
    );
  }
}

//* NEW WIDGET: Handles Authentication State and Initial Routing
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    //* 1. Initial State/Loading: Show Splash Screen
    //* We assume the initial async operations (Firebase.initializeApp, dotenv.load, etc.)
    //* were handled in main, but the Splash Screen can still be used for initial loading effects.

    return StreamBuilder<User?>(
      //* Listen for changes in the user's sign-in state
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        //* 2. Waiting State: Firebase is initializing or determining the user state
        if (snapshot.connectionState == ConnectionState.waiting) {
          //* You can show a simple loading indicator or the SplashScreen here
          return SplashScreen();
        }

        return MainScreen();
      },
    );
  }
}
