import 'dart:convert';
import 'package:http/http.dart' as http;
class ApiClient {
  static const String baseUrl ="https://wisby.donext.org";
  String? _idToken;
  void setToken(String token) {
    _idToken = token;
    print(
      'API Client - Token set: ${token.isNotEmpty ? "${token.substring(0, 20)}..." : "empty"}',
    );
  }
  void clearToken() {
    _idToken = null;
    print('API Client - Token cleared');
  }
  Map<String, String> _getHeaders() {
    final headers = {'Content-Type': 'application/json'};
    if (_idToken != null) {
      headers['Authorization'] = 'Bearer $_idToken';
      print('API Client - Adding Authorization header');
    } else {
      print(
        'API Client - WARNING: No token available for Authorization header',
      );
    }
    return headers;
  }
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl$endpoint'), headers: _getHeaders())
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  Map<String, dynamic> _handleResponse(http.Response response) {
    print(
      'API Response - Status: ${response.statusCode}, Body: ${response.body}',
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized - Please login again');
    } else if (response.statusCode == 403) {
      throw Exception('Access denied');
    } else if (response.statusCode == 500) {
      throw Exception(
        'Server error - Please check if you are logged in correctly',
      );
    } else {
      throw Exception(
        'Request failed with status ${response.statusCode}: ${response.body}',
      );
    }
  }
}