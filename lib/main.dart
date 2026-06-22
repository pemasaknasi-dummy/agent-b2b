import 'dart:async';
import 'dart:convert';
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
import 'package:travel_buddies_apps/pages/affiliate_home.dart';
import 'package:travel_buddies_apps/pages/affiliate.dart';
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
import 'package:travel_buddies_apps/services/deep_link_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
      );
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

//* Deduplication: track last processed identifier + time to prevent double navigation
String? _lastProcessedIdentifier;
DateTime? _lastProcessedTime;
const Duration _deduplicateCooldown = Duration(seconds: 3);

//* Flag to suppress stream events while initial link is being processed
bool _isProcessingInitialLink = false;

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

      //* Suppress stream events while we process the initial link
      _isProcessingInitialLink = true;

      await FirebaseAuth.instance.authStateChanges().first;

      //* Additional delay to allow the UI to rebuild after auth settles
      await Future.delayed(const Duration(milliseconds: 800));

      _retryCount = 0;
      _waitForNavigatorAndProcess(uri);

      //* Release suppression after a short window
      Future.delayed(const Duration(seconds: 3), () {
        _isProcessingInitialLink = false;
      });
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
      //* Skip stream events while initial link is still being processed
      if (_isProcessingInitialLink) {
        debugPrint(
          "Skipping stream deep link (initial link still processing): $uri",
        );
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
    if (pathParam != null && pathParam.isNotEmpty && pathParam != '/') {
      debugPrint("Smart link detected, extracting path: $pathParam");
      final innerUri = Uri.parse(
        'travelbuddies://${pathParam.replaceFirst('/', '')}',
      ).replace(queryParameters: link.queryParameters);
      return _processDeepLink(innerUri);
    }
    debugPrint("Smart link detected but no valid path parameter found");
    return;
  }

  //* Check for affiliate deep link
  if (_isAffiliateLink(link)) {
    debugPrint("Affiliate deep link detected: $link");
    _openAffiliateFromDeepLink();
    return;
  }

  String? tripIdentifier;

  //* Handle custom scheme: travelbuddies://trip/<id-or-slug>
  if (link.scheme == "travelbuddies") {
    if (link.host == "trip") {
      //* travelbuddies://trip/slug  → host="trip", pathSegments=["slug"]
      if (link.pathSegments.isNotEmpty) {
        tripIdentifier = link.pathSegments.first;
      } else if (link.path.isNotEmpty) {
        tripIdentifier = link.path.replaceFirst('/', '');
      }
    } else if (link.host.isEmpty && link.path.contains('/trip/')) {
      //* travelbuddies:///trip/slug  → host="", path="/trip/slug"
      final segments = link.pathSegments;
      final tripIdx = segments.indexOf('trip');
      if (tripIdx != -1 && tripIdx + 1 < segments.length) {
        tripIdentifier = segments[tripIdx + 1];
      }
    } else if (link.host.isNotEmpty && link.host != "trip") {
      //* travelbuddies://some-slug (host treated as slug, no path)
      //* or travelbuddies://trip (host="trip" but no path segments — edge case)
      final combined = '${link.host}${link.path}';
      if (combined.startsWith('trip/')) {
        tripIdentifier = combined.replaceFirst('trip/', '');
      }
    }
  }
  //* Handle HTTPS/Universal link: https://travelbuddies.co.id/trip/<id-or-slug>
  //* Also handles staging: https://banana.travelbuddies.co.id/trip/<id-or-slug>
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

  //* Extract and save affiliate link slug if present
  final affiliateLinkSlug = link.queryParameters['r'];
  if (affiliateLinkSlug != null && affiliateLinkSlug.isNotEmpty) {
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('affiliateLinkSlug', affiliateLinkSlug);
    });
  }

  _openTripFromIdentifier(tripIdentifier);
}

Future<void> _openTripFromIdentifier(String identifier) async {
  //* Deduplication: skip if same identifier was processed within the cooldown window
  final now = DateTime.now();
  if (_lastProcessedIdentifier == identifier &&
      _lastProcessedTime != null &&
      now.difference(_lastProcessedTime!) < _deduplicateCooldown) {
    debugPrint("Skipping duplicate navigation to trip: $identifier");
    return;
  }

  _lastProcessedIdentifier = identifier;
  _lastProcessedTime = now;

  //* Always save as pending destination first.
  //* If the feedback gate flow is currently active, we do NOT push directly —
  //* FeedbackGate / FeedbackGateScreen will consume this pending destination
  //* and navigate to DetailTrip after the feedback is completed or dismissed.
  DeepLinkService.pendingTripIdentifier = identifier;

  if (DeepLinkService.isFeedbackFlowActive) {
    debugPrint("FeedbackGate is active — deep link saved as pending: $identifier");
    return;
  }

  //* No feedback gate active: navigate directly and clear the pending flag.
  if (navigatorKey.currentState != null && navigatorKey.currentState!.mounted) {
    DeepLinkService.pendingTripIdentifier = null; // consumed by direct push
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

//* Check if the deep link is for the affiliate page
bool _isAffiliateLink(Uri link) {
  //* Custom scheme: travelbuddies://affiliate
  if (link.scheme == "travelbuddies") {
    if (link.host == "affiliate" || link.path == "/affiliate") {
      return true;
    }
    final combined = '${link.host}${link.path}';
    if (combined == 'affiliate' || combined.startsWith('affiliate/')) {
      return true;
    }
  }
  //* HTTPS Universal Links: https://<domain>.travelbuddies.co.id/affiliate
  if (link.scheme == "https" && link.host.contains("travelbuddies.co.id")) {
    if (link.pathSegments.isNotEmpty && link.pathSegments[0] == "affiliate") {
      return true;
    }
  }
  //* HTTP links: http://<domain>.travelbuddies.co.id/affiliate
  if (link.scheme == "http" && link.host.contains("travelbuddies.co.id")) {
    if (link.pathSegments.isNotEmpty && link.pathSegments[0] == "affiliate") {
      return true;
    }
  }
  return false;
}

//* Navigate to affiliate page based on application status
Future<void> _openAffiliateFromDeepLink() async {
  if (navigatorKey.currentState == null ||
      !navigatorKey.currentState!.mounted) {
    debugPrint("Navigator not available for affiliate navigation");
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString("auth_token");

  if (token == null || token.isEmpty) {
    navigatorKey.currentState!.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: "login"),
        builder: (_) => const Login(redirectToAffiliate: true),
      ),
    );
    return;
  }

  try {
    final response = await ApiService.get("/affiliate/applications/me");

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final data = body is Map && body.containsKey("data")
          ? body["data"]
          : body;
      final String status =
          (data is Map ? (data["status"] ?? "") : "").toString().toLowerCase();

      if (status == "approved") {
        navigatorKey.currentState!.push(
          MaterialPageRoute(
            settings: const RouteSettings(name: "affiliateHome"),
            builder: (_) => const AffiliateHome(isApproved: true),
          ),
        );
      } else if (status == "pending") {
        navigatorKey.currentState!.push(
          MaterialPageRoute(
            settings: const RouteSettings(name: "affiliateHome"),
            builder: (_) => const AffiliateHome(isApproved: false),
          ),
        );
      } else {
        //* Not registered → go to Affiliate landing page
        navigatorKey.currentState!.push(
          MaterialPageRoute(
            settings: const RouteSettings(name: "affiliate"),
            builder: (_) => const Affiliate(),
          ),
        );
      }
    } else {
      //* API error → fallback to Affiliate landing page
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          settings: const RouteSettings(name: "affiliate"),
          builder: (_) => const Affiliate(),
        ),
      );
    }
  } catch (e) {
    debugPrint("Error checking affiliate status from deep link: $e");
    if (navigatorKey.currentState != null &&
        navigatorKey.currentState!.mounted) {
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          settings: const RouteSettings(name: "affiliate"),
          builder: (_) => const Affiliate(),
        ),
      );
    }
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
            settings: settings,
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
