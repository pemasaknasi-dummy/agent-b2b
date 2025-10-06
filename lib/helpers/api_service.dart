import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final String? baseUrl = dotenv.env['API_BASE_URL'];

  //* Get auth token from SharedPreferences
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("auth_token");
  }

  //* Generic GET
  static Future<http.Response> get(String endpoint) async {
    final token = await _getToken();
    return http.get(
      Uri.parse("$baseUrl$endpoint"),
      headers: _headers(token),
    );
  }

  //* Generic POST
  static Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    final token = await _getToken();
    final url = Uri.parse("$baseUrl$endpoint");

    return http.post(
      url,
      headers: _headers(token),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  //* Generic PUT
  static Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    final token = await _getToken();
    return http.put(
      Uri.parse("$baseUrl$endpoint"),
      headers: _headers(token),
      body: jsonEncode(body),
    );
  }

  //* Generic DELETE
  static Future<http.Response> delete(String endpoint) async {
    final token = await _getToken();
    return http.delete(
      Uri.parse("$baseUrl$endpoint"),
      headers: _headers(token),
    );
  }
  
  //* Upload
  static Future<String?> uploadPhoto(File file, int userId) async {
  final token = await _getToken();
  final url = Uri.parse("$baseUrl/upload");

  final request = http.MultipartRequest('POST', url);
  request.headers['Authorization'] = 'Bearer $token';
  request.files.add(await http.MultipartFile.fromPath(
    'file',
    file.path,
    filename: basename(file.path),
  ));

  final response = await request.send();
  final responseBody = await response.stream.bytesToString();

  if (response.statusCode == 200) {
    final data = json.decode(responseBody);
    //* Adjust according to your backend response key
    return data['photo'] ?? data['photoUrl'] ?? data['url'];
  } else {
    print("Upload failed: ${response.statusCode} $responseBody");
    return null;
  }
}

  //* Common headers
  static Map<String, String> _headers(String? token) {
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    if (token != null) {
      headers["Authorization"] = "Bearer $token";
    }

    return headers;
  }
}
