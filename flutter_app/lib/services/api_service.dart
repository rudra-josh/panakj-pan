import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException, HandshakeException;
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  static Map<String, String> _headers(String? token) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static String _formatNetworkError(dynamic e) {
    final str = e.toString();
    if (str.contains('Failed to fetch') ||
        e is SocketException ||
        e is TimeoutException ||
        e is HandshakeException ||
        str.contains('ClientException') ||
        str.contains('Connection refused')) {
      return 'Unable to connect to server at ${ApiConfig.baseUrl}. Please check if the backend server is running.';
    }
    return str;
  }

  static Future<dynamic> get(String url, {String? token}) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: _headers(token))
          .timeout(const Duration(seconds: 15));
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(_formatNetworkError(e));
    }
  }

  static Future<dynamic> post(String url,
      {required Map<String, dynamic> body, String? token}) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: _headers(token),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(_formatNetworkError(e));
    }
  }

  static Future<dynamic> put(String url,
      {required Map<String, dynamic> body, String? token}) async {
    try {
      final response = await http
          .put(
            Uri.parse(url),
            headers: _headers(token),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(_formatNetworkError(e));
    }
  }

  static Future<dynamic> patch(String url,
      {required Map<String, dynamic> body, String? token}) async {
    try {
      final response = await http
          .patch(
            Uri.parse(url),
            headers: _headers(token),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(_formatNetworkError(e));
    }
  }

  static Future<dynamic> delete(String url, {String? token}) async {
    try {
      final response = await http
          .delete(Uri.parse(url), headers: _headers(token))
          .timeout(const Duration(seconds: 15));
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(_formatNetworkError(e));
    }
  }

  static dynamic _processResponse(http.Response response) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      String? message;
      if (body is Map) {
        final raw = body['error'] ?? body['message'];
        if (raw != null && raw.toString().trim().isNotEmpty) {
          message = raw.toString().trim();
        }
      }
      message ??= 'Request failed with status ${response.statusCode}';
      throw ApiException(message, response.statusCode);
    }
  }
}
