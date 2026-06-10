import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  /// Pending trip identifier from a deep link that has not yet been navigated to.
  /// Populated when a deep link is received while the feedback gate flow is active.
  /// Must be consumed (and cleared) by [consumePendingDestination].
  static String? pendingTripIdentifier;

  /// True while FeedbackGate / FeedbackGateScreen is in the navigation stack.
  /// When true, deep links are stored as pending instead of pushed directly.
  static bool isFeedbackFlowActive = false;

  /// Returns the pending trip identifier and clears it (one-time use).
  /// Returns null if there is no pending destination.
  static String? consumePendingDestination() {
    final val = pendingTripIdentifier;
    pendingTripIdentifier = null;
    return val;
  }

  final _appLinks = AppLinks();
  BuildContext? _context;

  void initialize(BuildContext context) {
    _context = context;

    //* Handle initial deep link (when app is opened from closed state)
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) {
        debugPrint("Initial deep link: $uri");
        _handleDeepLink(uri);
      }
    });

    //* Handle deep links while app is running
    _appLinks.uriLinkStream.listen(
      (uri) {
        debugPrint("Deep link received: $uri");
        _handleDeepLink(uri);
      },
      onError: (err) {
        debugPrint("Deep link error: $err");
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    if (_context == null || !_context!.mounted) return;

    debugPrint("Handling deep link: ${uri.toString()}");
    debugPrint(
      "  scheme: ${uri.scheme}, host: ${uri.host}, path: ${uri.path}, pathSegments: ${uri.pathSegments}",
    );

    //* Handle smart_link_redirect.html format:
    //* https://travelbuddies.co.id/smart_link_redirect.html?path=/trip/<id>
    if (uri.path.contains('smart_link_redirect.html')) {
      final pathParam = uri.queryParameters['path'];
      if (pathParam != null && pathParam.isNotEmpty && pathParam != '/') {
        debugPrint("Smart link detected, extracting path: $pathParam");
        final innerUri = Uri.parse(
          'travelbuddies://${pathParam.replaceFirst('/', '')}',
        );
        return _handleDeepLink(innerUri);
      }
      debugPrint("Smart link detected but no valid path parameter found");
      return;
    }

    String? tripIdentifier;

    //* Handle custom scheme: travelbuddies://trip/<id-or-slug>
    if (uri.scheme == "travelbuddies") {
      if (uri.host == "trip") {
        //* travelbuddies://trip/slug → host="trip", pathSegments=["slug"]
        if (uri.pathSegments.isNotEmpty) {
          tripIdentifier = uri.pathSegments.first;
        } else if (uri.path.isNotEmpty) {
          tripIdentifier = uri.path
              .replaceFirst('/trip/', '')
              .replaceFirst('/', '');
        }
      } else if (uri.host.isEmpty && uri.path.contains('/trip/')) {
        //* travelbuddies:///trip/slug → host="", path="/trip/slug"
        final segments = uri.pathSegments;
        final tripIdx = segments.indexOf('trip');
        if (tripIdx != -1 && tripIdx + 1 < segments.length) {
          tripIdentifier = segments[tripIdx + 1];
        }
      } else if (uri.host.isNotEmpty && uri.host != "trip") {
        final combined = '${uri.host}${uri.path}';
        if (combined.startsWith('trip/')) {
          tripIdentifier = combined.replaceFirst('trip/', '');
        }
      }
    }
    //* Handle HTTPS Universal Links (production + staging)
    //* https://travelbuddies.co.id/trip/<id-or-slug>
    //* https://banana.travelbuddies.co.id/trip/<id-or-slug>
    else if (uri.scheme == "https" &&
        uri.host.contains("travelbuddies.co.id")) {
      if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == "trip") {
        tripIdentifier = uri.pathSegments[1];
      }
    }

    if (tripIdentifier == null || tripIdentifier.isEmpty) {
      debugPrint("Could not extract trip identifier from deep link: $uri");
      return;
    }

    debugPrint("Navigating to trip: $tripIdentifier");
    final id = tripIdentifier;
    Navigator.of(
      _context!,
    ).push(MaterialPageRoute(builder: (context) => DetailTrip(identifier: id)));
  }
}
