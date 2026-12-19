import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _publicHeaders = {'Accept': 'application/json'};
  static String? _browserToken;

  static String get _tokenKey => 'bookhive.session.${ApiConfig.baseUrl}';

  static Future<void> removeLegacyToken() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('auth_token');
  }

  static Future<void> saveToken(String token) async {
    if (kIsWeb) {
      _browserToken = token;
    } else {
      await _storage.write(key: _tokenKey, value: token);
    }
  }

  static Future<String?> getToken() async {
    if (!ApiConfig.isConfigured) return null;
    return kIsWeb ? _browserToken : await _storage.read(key: _tokenKey);
  }

  static Future<void> removeToken() async {
    if (kIsWeb) {
      _browserToken = null;
    } else if (ApiConfig.isConfigured) {
      await _storage.delete(key: _tokenKey);
    }
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      ..._publicHeaders,
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> login(String email, String password) {
    return _postForToken('login', {
      'email': email,
      'password': password,
      'device_name': 'flutter-app',
    });
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phonenumber,
    required String location,
    String deviceName = 'flutter-app',
  }) {
    return _postForToken('register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'phonenumber': phonenumber,
      'location': location,
      'device_name': deviceName,
    });
  }

  static Future<Map<String, dynamic>> getUser() =>
      _request('GET', 'user', authenticated: true);

  static Future<Map<String, dynamic>> getUserById(String userId) async {
    final result = await _request(
      'GET',
      'users/${Uri.encodeComponent(userId)}',
      authenticated: true,
    );
    final data = result['data'];
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      result['data'] = data['data'];
    }
    return result;
  }

  static Future<Map<String, dynamic>> refreshToken() => _postForToken(
        'refresh-token',
        {'device_name': 'flutter-app'},
        authenticated: true,
      );

  static Future<Map<String, dynamic>> logout() async {
    final result = await _request('POST', 'logout', authenticated: true);
    await removeToken();
    return {
      'success': true,
      'message': result['success'] == true
          ? result['message']
          : 'Signed out on this device.',
    };
  }

  static Future<bool> isLoggedIn() async => await getToken() != null;

  static Future<Map<String, dynamic>> _postForToken(
    String path,
    Map<String, String> body, {
    bool authenticated = false,
  }) async {
    final result = await _request(
      'POST',
      path,
      authenticated: authenticated,
      body: body,
    );
    if (result['success'] != true) return result;

    final token = (result['data'] as Map<String, dynamic>).remove('token');
    if (token is! String || token.isEmpty) {
      return _error(
          'BookHive did not return a valid session. Please try again.');
    }
    try {
      await saveToken(token);
    } on Exception {
      return _error('BookHive could not save your session. Please try again.');
    }
    return result;
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    required bool authenticated,
    Map<String, String>? body,
  }) async {
    if (!ApiConfig.isConfigured) {
      return _error('The BookHive API address is missing from this build.');
    }
    final client = http.Client();
    try {
      final token = authenticated ? await getToken() : null;
      if (authenticated && token == null) {
        return _error('Please sign in to continue.');
      }

      final request =
          http.Request(method, Uri.parse('${ApiConfig.baseUrl}/$path'))
            ..followRedirects = false
            ..headers.addAll(_publicHeaders);
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=UTF-8';
        request.body = jsonEncode(body);
      }
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 401 && authenticated) {
        if (await getToken() == token) await removeToken();
        return _error('Your session has expired. Please sign in again.');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return _error('BookHive returned an unexpected response.');
      }
      final message = decoded['message'];
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': message is String ? message : 'Success',
          'data': decoded,
        };
      }
      return {
        ..._error(message is String && response.statusCode < 500
            ? message
            : 'BookHive could not complete the request.'),
        if (response.statusCode == 422) 'errors': decoded['errors'],
      };
    } on TimeoutException {
      return _error('The request timed out. Please try again.');
    } on FormatException {
      return _error('BookHive returned an unexpected response.');
    } on Exception {
      return _error('Could not reach BookHive. Please try again.');
    } finally {
      client.close();
    }
  }

  static Map<String, dynamic> _error(String message) => {
        'success': false,
        'message': message,
      };
}
