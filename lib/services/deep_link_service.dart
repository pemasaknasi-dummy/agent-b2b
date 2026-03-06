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

    //* Handle smart_link_redirect.html format:
    //* https://travelbuddies.co.id/smart_link_redirect.html?path=/trip/<id>
    if (uri.path.contains('smart_link_redirect.html')) {
      final pathParam = uri.queryParameters['path'];
      if (pathParam != null) {
        debugPrint("Smart link detected, extracting path: $pathParam");
        final innerUri = Uri.parse('travelbuddies://${pathParam.replaceFirst('/', '')}');
        return _handleDeepLink(innerUri);
      }
      debugPrint("Smart link detected but no path parameter found");
      return;
    }
    
    final path = uri.path;

    //* Parse trip identifier (id or slug) from path
    if (path.startsWith('/trip/') || (uri.host == 'trip' && path.startsWith('/'))) {
      final tripIdentifier = path.replaceFirst('/trip/', '').replaceFirst('/', '');

      if (tripIdentifier.isNotEmpty) {
        //* Navigate to trip detail page — pass identifier directly
        //* The backend API resolves both slugs and numeric IDs
        Navigator.of(_context!).push(
          MaterialPageRoute(
            builder: (context) => DetailTrip(identifier: tripIdentifier),
          ),
        );
      } else {
        debugPrint("Empty trip identifier from path: $path");
      }
    }
  }
}