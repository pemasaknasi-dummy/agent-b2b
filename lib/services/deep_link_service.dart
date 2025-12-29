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
    
    //* Parse trip ID from path
    if (path.startsWith('/trip/') || (uri.host == 'trip' && path.startsWith('/'))) {
      final tripIdStr = path.replaceFirst('/trip/', '').replaceFirst('/', '');
      final tripId = int.tryParse(tripIdStr);
      
      if (tripId != null) {
        debugPrint("Navigating to trip: $tripId");
        
        //* Navigate to trip detail page
        Navigator.of(_context!).push(
          MaterialPageRoute(
            builder: (context) => DetailTrip(tripId: tripId),
          ),
        );
      } else {
        debugPrint("Invalid trip ID: $tripIdStr");
      }
    }
  }
}