import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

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
    _appLinks.uriLinkStream.listen((uri) {
      debugPrint("Deep link received: $uri");
      _handleDeepLink(uri);
    }, onError: (err) {
      debugPrint("Deep link error: $err");
    });
  }

  void _handleDeepLink(Uri uri) {
    if (_context == null || !_context!.mounted) return;
    
    debugPrint("Handling deep link: ${uri.toString()}");
    debugPrint("Path: ${uri.path}");
    debugPrint("Host: ${uri.host}");
    
    // Handle both formats:
    // https://travelbuddies.co.id/trip/32
    // travelbuddies://trip/32
    
    final path = uri.path;
    
    int? extractTripIdFromSlug(String slug) {
      final abMatch = RegExp(r'(?:^|-)ab(\d+)$', caseSensitive: false).firstMatch(slug);
      if (abMatch != null) return int.tryParse(abMatch.group(1) ?? "");
      final digitsMatch = RegExp(r'(\d+)$').firstMatch(slug);
      if (digitsMatch != null) return int.tryParse(digitsMatch.group(1) ?? "");
      return null;
    }

    //* Parse trip identifier (id or slug) from path
    if (path.startsWith('/trip/') || (uri.host == 'trip' && path.startsWith('/'))) {
      final tripIdentifier = path.replaceFirst('/trip/', '').replaceFirst('/', '');
      final tripId = int.tryParse(tripIdentifier) ?? extractTripIdFromSlug(tripIdentifier);

      if (tripId != null) {
        debugPrint("Navigating to trip: $tripId (from: $tripIdentifier)");

        //* Navigate to trip detail page
        Navigator.of(_context!).push(
          MaterialPageRoute(
            builder: (context) => DetailTrip(tripId: tripId),
          ),
        );
      } else {
        debugPrint("Invalid trip identifier: $tripIdentifier");
      }
    }
  }
}