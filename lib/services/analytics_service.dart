import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // --- GENERAL EVENTS ---

  static Future<void> logAppOpen() async {
    await _analytics.logAppOpen();
  }

  static Future<void> logSignUp({required String method}) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  static Future<void> logLogin({required String method}) async {
    await _analytics.logLogin(loginMethod: method);
  }

  // --- PAGE VIEW EVENTS ---

  static Future<void> logViewHomepage() async {
    await _analytics.logEvent(name: 'view_homepage');
  }

  static Future<void> logViewPopularDestination() async {
    await _analytics.logEvent(name: 'view_popular_destination');
  }

  static Future<void> logViewRecommendationDestination() async {
    await _analytics.logEvent(name: 'view_recommendation_destination');
  }

  static Future<void> logViewOpenTrip() async {
    await _analytics.logEvent(name: 'view_open_trip');
  }

  static Future<void> logViewPrivateTrip() async {
    await _analytics.logEvent(name: 'view_private_trip');
  }

  static Future<void> logViewPromo() async {
    await _analytics.logEvent(name: 'view_promo');
  }

  static Future<void> logViewTripHistory() async {
    await _analytics.logEvent(name: 'view_trip_history');
  }

  static Future<void> logViewDestination({required int destinationId, String? destinationName}) async {
    await _analytics.logEvent(
      name: 'view_destination',
      parameters: {
        'destination_id': destinationId,
        if (destinationName != null) 'destination_name': destinationName,
      },
    );
  }

  static Future<void> logViewProfile() async {
    await _analytics.logEvent(name: 'view_profile');
  }

  static Future<void> logViewEditProfile() async {
    await _analytics.logEvent(name: 'view_edit_profile');
  }

  static Future<void> logViewAffiliate() async {
    await _analytics.logEvent(name: 'view_affiliate');
  }

  static Future<void> logViewFeedback({required int bookingId}) async {
    await _analytics.logEvent(
      name: 'view_feedback',
      parameters: {'booking_id': bookingId},
    );
  }

  static Future<void> logSubmitFeedback({required int bookingId}) async {
    await _analytics.logEvent(
      name: 'submit_feedback',
      parameters: {'booking_id': bookingId},
    );
  }

  static Future<void> logViewDocumentation() async {
    await _analytics.logEvent(name: 'view_documentation');
  }

  static Future<void> logViewForgotPassword() async {
    await _analytics.logEvent(name: 'view_forgot_password');
  }

  static Future<void> logViewDetailOrder({required int tripId}) async {
    await _analytics.logEvent(
      name: 'view_detail_order',
      parameters: {'trip_id': tripId},
    );
  }

  static Future<void> logViewOrderSummary({required int tripId}) async {
    await _analytics.logEvent(
      name: 'view_order_summary',
      parameters: {'trip_id': tripId},
    );
  }

  static Future<void> logViewAffiliateRegistration() async {
    await _analytics.logEvent(name: 'view_affiliate_registration');
  }

  static Future<void> logViewAffiliateCommission() async {
    await _analytics.logEvent(name: 'view_affiliate_commission');
  }

  static Future<void> logViewGallery() async {
    await _analytics.logEvent(name: 'view_gallery');
  }

  // --- CLICK / INTERACTION EVENTS ---

  static Future<void> logClickPilihJadwal() async {
    await _analytics.logEvent(name: 'click_pilih_jadwal');
  }

  static Future<void> logClickKonfirmasiPemesanan() async {
    await _analytics.logEvent(name: 'click_konfirmasi_pemesanan');
  }

  static Future<void> logClickLanjutkanPembayaran() async {
    await _analytics.logEvent(name: 'click_lanjutkan_pembayaran');
  }

  static Future<void> logClickKonfirmasiPembayaran() async {
    await _analytics.logEvent(name: 'click_konfirmasi_pembayaran');
  }

  // --- PURCHASE EVENT ---

  static Future<void> logPurchase({
    required String transactionId,
    required double value,
    String currency = 'IDR',
  }) async {
    await _analytics.logEvent(
      name: 'purchase',
      parameters: {
        'transaction_id': transactionId,
        'value': value,
        'currency': currency,
      },
    );
    debugPrint('Analytics: Purchase logged - ID: $transactionId, Value: $value');
  }

  // --- USER PROPERTIES ---

  static Future<void> setUserIdentifier(String? userId) async {
    await _analytics.setUserId(id: userId);
  }
}
