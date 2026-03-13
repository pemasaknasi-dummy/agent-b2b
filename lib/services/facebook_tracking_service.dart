import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

class FacebookTrackingService {
  static final FacebookAppEvents _facebookAppEvents = FacebookAppEvents();

  static Future<void> requestTracking() async {
    final status = await AppTrackingTransparency.requestTrackingAuthorization();

    if (status == TrackingStatus.authorized) {
      await _facebookAppEvents.setAdvertiserTracking(enabled: true);
    } else {
      await _facebookAppEvents.setAdvertiserTracking(enabled: false);
    }

    await _facebookAppEvents.logEvent(name: "fb_mobile_activate_app");
  }
}