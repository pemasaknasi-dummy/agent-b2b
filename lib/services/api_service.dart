// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final String? baseUrl = dotenv.env['API_BASE_URL'];

  // Todo: TOKEN MANAGEMENT LOGIC

  //* Get access token
  static Future<String?> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("auth_token");
  }

  //* Save new tokens
  static Future<void> _saveTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInMinutes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("auth_token", accessToken);
    await prefs.setString("refresh_token", refreshToken);
    await prefs.setInt(
      "token_expiry",
      DateTime.now()
          .add(Duration(minutes: expiresInMinutes))
          .millisecondsSinceEpoch,
    );
  }

  //* Clear tokens (logout)
  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("auth_token");
    await prefs.remove("refresh_token");
    await prefs.remove("token_expiry");
  }

  // Todo: REFRESH TOKEN FLOW

  static Future<bool> refreshTokenFlow({BuildContext? context}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString("refresh_token");

      if (refreshToken == null) return false;

      final url = Uri.parse("$baseUrl/auth/refresh-token");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"refreshToken": refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccessToken = data["token"];
        final newRefreshToken = data["refreshToken"];

        await _saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
          expiresInMinutes: 15,
        );
        debugPrint("Token refreshed successfully");
        return true;
      } else {
        debugPrint("Failed to refresh token: ${response.statusCode}");
        await clearTokens();

        //* Auto logout when context is available
        if (context != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil("login", (r) => false);
          });
        }

        return false;
      }
    } catch (e) {
      debugPrint("Exception while refreshing token");
      await clearTokens();
      if (context != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushNamedAndRemoveUntil("login", (r) => false);
        });
      }
      return false;
    }
  }

  //* Check token validity before every request
  static Future<void> _ensureTokenValid({BuildContext? context}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("auth_token");
      final refreshToken = prefs.getString("refresh_token");
      final expiry = prefs.getInt("token_expiry");

      //*No tokens saved → skip
      if (token == null || refreshToken == null || expiry == null) {
        debugPrint("No token or refreshToken found in storage.");
        return;
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final timeLeft = expiry - now;

      //* If token is expired or expiring in <= 60 seconds, refresh it
      if (timeLeft <= 60000) {
        final refreshed = await refreshTokenFlow(context: context);
        if (!refreshed) {
          debugPrint("Token refresh failed or expired.");
          await clearTokens();

          //* optional auto redirect if in UI context
          if (context != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil("login", (r) => false);
            });
          }
        } else {
          debugPrint("Token refreshed successfully");
        }
      }
    } catch (e) {
      debugPrint("Error while ensuring token validity");
    }
  }

  //* Save Token to local storage
  static Future<void> initializeAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("auth_token");
    final userId = prefs.getInt("userId");

    // Todo: Debug Token and UserId loaded
    if (token != null && userId != null) {
      debugPrint("Token and userId loaded successfully");
    } else {
      debugPrint("No saved token or userId found");
    }
  }

  // Todo: API REQUEST HELPERS

  static Map<String, String> _headers(String? token) {
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    if (token != null) headers["Authorization"] = "Bearer $token";
    return headers;
  }

  //* GET user by ID
  static Future<Map<String, dynamic>?> getCurrentUser(int userId) async {
    try {
      await _ensureTokenValid(); //* make sure token is fresh
      final token = await _getAccessToken(); //* use the correct stored key

      if (token == null) {
        debugPrint("No token found in storage.");
        return null;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/users/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["data"] ?? data;
      } else {
        debugPrint(
          "Failed to load user: ${response.statusCode} - ${response.body}",
        );
        return null;
      }
    } catch (e) {
      debugPrint("Error fetching user");
      return null;
    }
  }

  //* GET booking history
  static Future<List<dynamic>> getBookingHistory(int userId) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/users/booking-history");

      final response = await http.get(url, headers: _headers(token));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        //* handle multiple response formats
        if (decoded is List) {
          return decoded;
        } else if (decoded is Map) {
          if (decoded['data'] is List) {
            return decoded['data'];
          } else if (decoded['items'] is List) {
            return decoded['items']; //* your current backend structure
          }
        }

        debugPrint("Unexpected format: $decoded");
        return [];
      } else {
        debugPrint("Failed to load booking history: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      debugPrint("Error fetching booking history");
      return [];
    }
  }

  //* GET booking history (paginated)
  static Future<Map?> getBookingHistoryPaged({
    required int userId,
    required int page,
    int pageSize = 10,
  }) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();

      final uri = Uri.parse("$baseUrl/users/booking-history").replace(
        queryParameters: {
          "page": page.toString(),
          "pageSize": pageSize.toString(),
        },
      );

      final response = await http.get(uri, headers: _headers(token));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map && decoded["items"] is List) {
          return decoded;
        }

        debugPrint("Unexpected booking history format: $decoded");
        return null;
      }

      debugPrint("Failed booking history: ${response.statusCode}");
      return null;
    } catch (e) {
      debugPrint("Error fetching paged booking history");
      return null;
    }
  }

  //* GET booking by ID
  static Future<Map<String, dynamic>?> getBookingById(int bookingId) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/users/bookings/$bookingId");

      final response = await http.get(url, headers: _headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        debugPrint("Error fetching booking detail: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint("Exception in getBookingById");
      return null;
    }
  }

  //* GET Feedback by bookingId
  static Future<Map<String, dynamic>?> fetchFeedback(int bookingId) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();

      final url = Uri.parse("$baseUrl/feedbacks/booking/$bookingId");
      final response = await http.get(url, headers: _headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["data"] ?? data;
      }

      if (response.statusCode == 404) {
        //* No feedback yet — valid case
        return null;
      }

      debugPrint(
        "Failed to fetch feedback: ${response.statusCode} → ${response.body}",
      );
      return null;
    } catch (e) {
      debugPrint("Error fetching feedback");
      return null;
    }
  }

  //* GET all pending feedbacks
  static Future<List<dynamic>> getAllPendingFeedbacks() async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/feedbacks/pending");

      final response = await http.get(url, headers: _headers(token));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        return body["items"] ?? [];
      }

      return [];
    } catch (e) {
      debugPrint("Error fetching pending feedbacks");
      return [];
    }
  }

  //* GET pending feedbacks (bookings that need feedback)
  static Future<List<dynamic>> getPendingFeedbacks() async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/feedbacks/pending-single");

      final response = await http.get(url, headers: _headers(token));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        return body["items"] ?? [];
      }

      return [];
    } catch (e) {
      debugPrint("Error fetching pending feedbacks");
      return [];
    }
  }

  //* GET Documentation links by bookingId
  static Future<Map<String, dynamic>?> fetchDocumentationLinks(
    int bookingId,
  ) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();

      final url = Uri.parse("$baseUrl/users/bookings/$bookingId");
      final response = await http.get(url, headers: _headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["data"] ?? data;
      }

      if (response.statusCode == 404) {
        return null; //* No documentation yet
      }

      debugPrint(
        "Failed to fetch documentation links: ${response.statusCode} → ${response.body}",
      );
      return null;
    } catch (e) {
      debugPrint("Error fetching documentation links");
      return null;
    }
  }

  //* Generic GET
  static Future<http.Response> get(String endpoint) async {
    await _ensureTokenValid();
    final token = await _getAccessToken();
    final url = Uri.parse("$baseUrl$endpoint");
    var response = await http.get(url, headers: _headers(token));

    if (response.statusCode == 401 || response.statusCode == 403) {
      final refreshed = await refreshTokenFlow();
      if (refreshed) {
        final newToken = await _getAccessToken();
        response = await http.get(url, headers: _headers(newToken));
      }
    }

    return response;
  }

  //* public unauthenticated GET
  static Future<http.Response> publicGet(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse(
      "$baseUrl$endpoint",
    ).replace(queryParameters: queryParameters);
    return http.get(
      uri,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    );
  }

  //* GET terms and conditions
  static Future<Map<String, dynamic>?> getTermsAndConditions() async {
    try {
      final response = await publicGet("/terms/published");
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint("Error fetching terms and conditions: $e");
      return null;
    }
  }

  //* Generic POST
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    await _ensureTokenValid();
    final token = await _getAccessToken();
    final url = Uri.parse("$baseUrl$endpoint");

    var response = await http.post(
      url,
      headers: _headers(token),
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode == 401 || response.statusCode == 403) {
      final refreshed = await refreshTokenFlow();
      if (refreshed) {
        final newToken = await _getAccessToken();
        response = await http.post(
          url,
          headers: _headers(newToken),
          body: body != null ? jsonEncode(body) : null,
        );
      }
    }

    return response;
  }

  //* Generic PUT
  static Future<http.Response> put(String endpoint, dynamic body) async {
    await _ensureTokenValid();
    final token = await _getAccessToken();
    final url = Uri.parse("$baseUrl$endpoint");

    var response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode(body),
    );

    if (response.statusCode == 401 || response.statusCode == 403) {
      final refreshed = await refreshTokenFlow();
      if (refreshed) {
        final newToken = await _getAccessToken();
        response = await http.put(
          url,
          headers: _headers(newToken),
          body: jsonEncode(body),
        );
      }
    }

    return response;
  }

  //* Generic DELETE
  static Future<http.Response> delete(String endpoint) async {
    await _ensureTokenValid();
    final token = await _getAccessToken();
    final url = Uri.parse("$baseUrl$endpoint");

    var response = await http.delete(url, headers: _headers(token));

    if (response.statusCode == 401 || response.statusCode == 403) {
      final refreshed = await refreshTokenFlow();
      if (refreshed) {
        final newToken = await _getAccessToken();
        response = await http.delete(url, headers: _headers(newToken));
      }
    }

    return response;
  }

  //* Upload
  static Future<String?> uploadPhoto(File file, int userId) async {
    await _ensureTokenValid();
    final token = await _getAccessToken();
    final url = Uri.parse("$baseUrl/upload");

    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: basename(file.path),
      ),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = json.decode(responseBody);
      return data['photo'] ?? data['photoUrl'] ?? data['url'];
    } else if (response.statusCode == 401) {
      final refreshed = await refreshTokenFlow();
      if (refreshed) {
        final newToken = await _getAccessToken();
        request.headers['Authorization'] = 'Bearer $newToken';
        final retry = await request.send();
        final retryBody = await retry.stream.bytesToString();
        if (retry.statusCode == 200) {
          final data = json.decode(retryBody);
          return data['photo'] ?? data['photoUrl'] ?? data['url'];
        }
      }
    }

    debugPrint("Upload failed: ${response.statusCode} $responseBody");
    return null;
  }

  //* Create booking & process payment
  static Future<Map<String, dynamic>?> createBooking(
    int tripId,
    Map<String, dynamic> payload,
  ) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/bookings/$tripId");

      final response = await http.post(
        url,
        headers: _headers(token),
        body: jsonEncode(payload),
      );

      // NOTE: Do NOT retry POST requests on 401/403.
      // Retrying a non-idempotent booking request can create duplicate bookings
      // because the backend may have already processed the first request.
      return _handleBookingResponse(response);
    } catch (e) {
      debugPrint("Booking error");
      return {"error": "Terjadi kesalahan jaringan"};
    }
  }

  //* Create repayment
  static Future<Map<String, dynamic>?> createRepayment(
    int bookingId,
    Map<String, dynamic> payload,
  ) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/bookings/repayment/$bookingId");

      final response = await http.post(
        url,
        headers: _headers(token),
        body: jsonEncode(payload),
      );

      if (response.statusCode == 401 || response.statusCode == 403) {
        final refreshed = await refreshTokenFlow();
        if (refreshed) {
          final newToken = await _getAccessToken();
          final retryResponse = await http.post(
            url,
            headers: _headers(newToken),
            body: jsonEncode(payload),
          );
          return _handleBookingResponse(retryResponse);
        }
      }

      return _handleBookingResponse(response);
    } catch (e) {
      debugPrint("Repayment error");
      return {"error": "Terjadi kesalahan jaringan"};
    }
  }

  //* Create Feedback
  static Future<Map<String, dynamic>?> createFeedback(
    Map<String, dynamic> payload,
  ) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();

      final url = Uri.parse("$baseUrl/feedbacks");

      final response = await http.post(
        url,
        headers: _headers(token),
        body: jsonEncode(payload),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      debugPrint(
        "Failed to create feedback: ${response.statusCode} → ${response.body}",
      );
      return null;
    } catch (e) {
      debugPrint("Error creating feedback");
      return null;
    }
  }

  //* Create Private Trip Lead (Family & Community Form)
  static Future<http.Response> createPrivateTripLead(
    Map<String, dynamic> payload,
  ) async {
    await _ensureTokenValid();
    final token = await _getAccessToken();
    final url = Uri.parse("$baseUrl/leads-private-trip/public");

    debugPrint("Sending Private Trip Lead: $payload");

    var response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode(payload),
    );

    // retry once if 401/403
    if (response.statusCode == 401 || response.statusCode == 403) {
      final refreshed = await refreshTokenFlow();
      if (refreshed) {
        final newToken = await _getAccessToken();
        response = await http.post(
          url,
          headers: _headers(newToken),
          body: jsonEncode(payload),
        );
      }
    }

    return response;
  }

  //* Get summary price for repayment
  static Future<Map<String, dynamic>?> getRepaymentSummaryPrice(
    int bookingId,
    Map<String, dynamic> body,
  ) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/bookings/repayment/$bookingId/summary");

      var response = await http.post(
        url,
        headers: _headers(token),
        body: jsonEncode(body),
      );

      if (response.statusCode == 401 || response.statusCode == 403) {
        final refreshed = await refreshTokenFlow();
        if (refreshed) {
          final newToken = await _getAccessToken();
          response = await http.post(
            url,
            headers: _headers(newToken),
            body: jsonEncode(body),
          );
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data is Map<String, dynamic> ? data : null;
      }

      debugPrint(
        "Failed to get repayment summary price: ${response.statusCode} → ${response.body}",
      );
      return null;
    } catch (e) {
      debugPrint("Error fetching repayment summary price: $e");
      return null;
    }
  }

  //* Get summary price for order (add-ons, promo, slots)
  static Future<Map<String, dynamic>?> getSummaryPrice(
    Map<String, dynamic> body,
  ) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();
      final url = Uri.parse("$baseUrl/bookings/summary-price");

      var response = await http.post(
        url,
        headers: _headers(token),
        body: jsonEncode(body),
      );

      if (response.statusCode == 401 || response.statusCode == 403) {
        final refreshed = await refreshTokenFlow();
        if (refreshed) {
          final newToken = await _getAccessToken();
          response = await http.post(
            url,
            headers: _headers(newToken),
            body: jsonEncode(body),
          );
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data is Map<String, dynamic> ? data : null;
      }

      debugPrint(
        "Failed to get summary price: ${response.statusCode} → ${response.body}",
      );
      return null;
    } catch (e) {
      debugPrint("Error fetching summary price: $e");
      return null;
    }
  }

  //* Get add participants summary price
  static Future<Map<String, dynamic>?> getAddParticipantsSummaryPrice(
    int bookingId,
    Map<String, dynamic> body,
  ) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();

      final url = Uri.parse(
        "$baseUrl/bookings/$bookingId/add-participants-summary",
      );

      var response = await http.post(
        url,
        headers: _headers(token),
        body: jsonEncode(body),
      );

      // Fallback: If 404/405, maybe it's a GET request?
      if (response.statusCode == 404 || response.statusCode == 405) {
        final getUrl = Uri.parse(
          "$baseUrl/bookings/$bookingId/add-participants-summary",
        );
        response = await http.get(getUrl, headers: _headers(token));
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        final refreshed = await refreshTokenFlow();
        if (refreshed) {
          final newToken = await _getAccessToken();
          response = await http.post(
            url,
            headers: _headers(newToken),
            body: jsonEncode(body),
          );

          if (response.statusCode == 404 || response.statusCode == 405) {
            final getUrl = Uri.parse(
              "$baseUrl/bookings/$bookingId/add-participants-summary",
            );
            response = await http.get(getUrl, headers: _headers(newToken));
          }
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data is Map<String, dynamic> ? data : null;
      }

      debugPrint(
        "Failed to get add participants summary price: ${response.statusCode} → ${response.body}",
      );
      return null;
    } catch (e) {
      debugPrint("Error fetching add participants summary price: $e");
      return null;
    }
  }

  //* Save FCM Token
  static Future<bool> saveFcmToken(String token) async {
    try {
      await _ensureTokenValid();
      final accessToken = await _getAccessToken();
      if (accessToken == null) return false;

      // Determine platform
      String deviceType = "unknown";
      if (Platform.isAndroid) deviceType = "android";
      if (Platform.isIOS) deviceType = "ios";

      final url = Uri.parse("$baseUrl/users/fcm-token");
      final response = await http.post(
        url,
        headers: _headers(accessToken),
        body: jsonEncode({"token": token, "deviceType": deviceType}),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint("Error saving FCM token: $e");
      return false;
    }
  }

  //* Helper to handle booking response
  static Map<String, dynamic>? _handleBookingResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return data;
      } else {
        debugPrint("Booking failed [${response.statusCode}]: ${response.body}");
        data["error"] =
            data["error"] ?? data["message"] ?? "Gagal membuat booking";
        return data;
      }
    } catch (e) {
      debugPrint("Error parsing booking response");
      return {"error": "Respon server tidak valid"};
    }
  }

  //* Verify Affiliate Referral Code
  static Future<Map<String, dynamic>> verifyReferralCode(String code) async {
    try {
      final response = await get('/affiliate/verify-referral/$code');

      final data = jsonDecode(response.body);
      data['statusCode'] = response.statusCode;
      return data;
    } catch (e) {
      debugPrint("Error verifying referral code: $e");
      return {
        "success": false,
        "message": "Terjadi kesalahan koneksi",
        "statusCode": 500,
      };
    }
  }

  // Todo: INVOICE

  //* Complete / update participant data
  static Future<void> completeParticipants({
    required int bookingId,
    required int? bookingParticipantId,
    required Map<String, dynamic> data,
  }) async {
    final body = {
      "participants": [
        {
          ...data,
          if (bookingParticipantId != null) "id": bookingParticipantId,
          if (data['email'] == null) "email": "",
          if (data['noKtp'] == null) "noKtp": "",
          if (data['gender'] == null) "gender": "",
          if (data['dateOfBirth'] == null) "dateOfBirth": "",
        }
      ]
    };

    final response = await put(
      '/bookings/$bookingId/complete-participants',
      body,
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw Exception(
        'Gagal memperbarui data peserta: ${response.statusCode} → ${response.body}',
      );
    }
  }

  /// Fetch raw PDF bytes untuk invoice tertentu.
  /// Returns [Uint8List] berisi bytes PDF, atau null jika gagal.
  static Future<Uint8List?> getInvoicePdf({
    required int bookingId,
    required String invoiceNumber,
  }) async {
    try {
      await _ensureTokenValid();
      final token = await _getAccessToken();

      final uri = Uri.parse(
        "$baseUrl/bookings/$bookingId/invoice/pdf",
      ).replace(queryParameters: {"inv": invoiceNumber});

      final response = await http.get(
        uri,
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/pdf",
        },
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        debugPrint(
          "Failed to fetch invoice PDF [$invoiceNumber]: ${response.statusCode}",
        );
        return null;
      }
    } catch (e) {
      debugPrint("Error fetching invoice PDF: $e");
      return null;
    }
  }
}
