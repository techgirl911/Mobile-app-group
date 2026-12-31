import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Api {
  static const _custom = String.fromEnvironment('API_URL');

  // The Android emulator reaches your computer through 10.0.2.2
  static String get baseUrl {
    if (_custom.isNotEmpty) return _custom;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  // Kept until the app closes
  static String? token;
  static Map<String, dynamic>? user;

  static Map<String, String> get _auth =>
      token == null ? {} : {'Authorization': 'Bearer $token'};

  static Future<dynamic> get(String path) => _send('GET', path);
  static Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _send('POST', path, body);
  static Future<dynamic> patch(String path, [Map<String, dynamic>? body]) =>
      _send('PATCH', path, body);

  static Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) {
    final request = http.Request(method, Uri.parse('$baseUrl/api$path'))
      ..headers.addAll(_auth);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _finish(request);
  }

  // For photos: files maps a field name to (bytes, filename)
  static Future<dynamic> upload(
    String path, {
    Map<String, String> fields = const {},
    required Map<String, (Uint8List, String)> files,
  }) {
    final request =
        http.MultipartRequest('POST', Uri.parse('$baseUrl/api$path'))
          ..headers.addAll(_auth)
          ..fields.addAll(fields);
    files.forEach((field, file) {
      request.files.add(
        http.MultipartFile.fromBytes(field, file.$1, filename: file.$2),
      );
    });
    return _finish(request);
  }

  static Future<dynamic> _finish(http.BaseRequest request) async {
    http.Response response;
    try {
      final streamed = await request.send().timeout(
        const Duration(seconds: 30),
      );
      response = await http.Response.fromStream(streamed);
    } catch (_) {
      throw ApiException('Cannot reach the server. Check your connection.');
    }

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw ApiException('Unexpected server response');
    }

    if (response.statusCode >= 400) {
      throw ApiException(data is Map ? '${data['error']}' : 'Request failed');
    }
    return data;
  }

  static Future<void> register({
    required String fullName,
    required String login,
    required String password,
    required String role, // 'farmer' or 'investor'
  }) => post('/auth/register', {
    'fullName': fullName,
    'login': login,
    'password': password,
    'role': role,
  });

  static Future<void> signIn(String login, String password) =>
      post('/auth/login', {'login': login, 'password': password});

  static Future<void> verifyOtp(String login, String code) async {
    final data = await post('/auth/verify-otp', {'login': login, 'code': code});
    token = data['token'];
    user = data['user'];
  }
}
