import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);
  @override
  String toString() => 'ApiException($statusCode): $message';
}

class UserService {
  final String baseUrl;
  final http.Client _client;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  static const Duration _timeout = Duration(seconds: 30);

  UserService({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(_timeout);
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout);
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout);
        case 'DELETE':
          response = await _client.delete(uri, headers: headers).timeout(_timeout);
        default:
          throw ArgumentError('Unsupported method: $method');
      }
    } on TimeoutException {
      if (_retryCount < _maxRetries) {
        _retryCount++;
        await Future.delayed(Duration(seconds: _retryCount * 2));
        return _request(method, path, body: body);
      }
      throw const ApiException(408, 'Request timeout after max retries');
    }

    _retryCount = 0;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
    }

    throw ApiException(response.statusCode, response.body);
  }

  Future<List<Map<String, dynamic>>> getUsers({
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _request('GET', '/api/users?page=$page&limit=$limit');
    final users = result['data'] as List<dynamic>? ?? [];
    return users.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getUserById(String id) async {
    final result = await _request('GET', '/api/users/$id');
    return result['data'] as Map<String, dynamic>? ?? result;
  }

  Future<Map<String, dynamic>> updateUser(
    String id,
    Map<String, dynamic> updates,
  ) async {
    final result = await _request('PUT', '/api/users/$id', body: updates);
    return result['data'] as Map<String, dynamic>? ?? result;
  }

  void dispose() => _client.close();
}
