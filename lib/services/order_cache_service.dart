import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class OrderCacheService {
  static const String _orderCacheKey = 'pending_order_cache';

  //* Save order data before redirecting to login
  static Future<void> saveOrderData({
    required int tripId,
    required int? selectedDateId,
    required Map<String, dynamic>? pemesanData,
    required List<Map<String, dynamic>> participants,
    required int totalOrder,
    required int totalTripPrice,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    final orderData = {
      'tripId': tripId,
      'selectedDateId': selectedDateId,
      'pemesanData': pemesanData,
      'participants': participants,
      'totalOrder': totalOrder,
      'totalTripPrice': totalTripPrice,
      'timestamp': DateTime.now().toIso8601String(),
    };

    await prefs.setString(_orderCacheKey, jsonEncode(orderData));
  }

  //* Retrieve cached order data
  static Future<Map<String, dynamic>?> getOrderData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_orderCacheKey);
    
    if (jsonString == null) return null;
    
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      
      //* Check if data is less than 1 hour old
      final timestamp = DateTime.parse(data['timestamp'] as String);
      if (DateTime.now().difference(timestamp).inHours > 1) {
        await clearOrderData();
        return null;
      }
      
      return data;
    } catch (e) {
      return null;
    }
  }

  //* Clear cached order data
  static Future<void> clearOrderData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_orderCacheKey);
  }

  //* Check if there's pending order data
  static Future<bool> hasPendingOrder() async {
    final data = await getOrderData();
    return data != null;
  }
}