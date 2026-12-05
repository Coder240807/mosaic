import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// REST client using the same API host, cookie names, and Bearer authentication
/// contract as the Android implementation.
class ApiClient {
  ApiClient({http.Client? client, FlutterSecureStorage? storage})
      : _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage();

  static final Uri baseUri = Uri.parse('https://caisaara.app/');
  static const _accessKey = 'mosaic.access_token';
  static const _refreshKey = 'mosaic.refresh_token';
  static const _guestKey = 'mosaic.guest_id';
  final http.Client _client;
  final FlutterSecureStorage _storage;

  Future<bool> get hasSession async =>
      (await _storage.read(key: _refreshKey)) != null ||
      (await _storage.read(key: _guestKey)) != null;

  Future<String?> get guestId => _storage.read(key: _guestKey);

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
      _storage.delete(key: _guestKey),
    ]);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _send('POST', 'login', body: {
      'username': username.trim(),
      'password': password,
    });
    return _decode(response);
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await _send('POST', 'register', body: {
      'username': username.trim(),
      'email': email.trim(),
      'password': password,
    });
    return _decode(response);
  }

  Future<Map<String, dynamic>> verifyRegistration(
      String email, String code) async {
    final response = await _send('POST', 'verify-registration', body: {
      'email': email.trim(),
      'code': code.trim(),
    });
    return _decode(response);
  }

  Future<void> guestLogin() async {
    if (await guestId != null) return;
    final response = await _send('POST', 'guest-login');
    final decoded = _decode(response);
    final data = decoded['data'];
    final id = data is Map ? (data['guest_id'] ?? data['guestId']) : null;
    if (id == null || id.toString().isEmpty) {
      throw ApiException('The server did not return a guest session.');
    }
    await _storage.write(key: _guestKey, value: id.toString());
  }

  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, String>? query}) async {
    final response = await _send('GET', path, query: query);
    return _decode(response);
  }

  Future<Map<String, dynamic>> postJson(String path,
      {Map<String, dynamic>? body}) async {
    final response = await _send('POST', path, body: body ?? const {});
    return _decode(response);
  }

  Future<http.Response> _send(String method, String path,
      {Map<String, dynamic>? body,
      Map<String, String>? query,
      bool retry = true}) async {
    final uri = baseUri.resolve(path).replace(queryParameters: query);
    final headers = <String, String>{'Accept': 'application/json'};
    const publicPaths = {
      'register',
      'login',
      'guest-login',
      'refresh',
      'logout',
      'logout-all',
      'verify-registration',
      'forgot-password',
      'verify-reset-code',
      'reset-password',
    };
    final access = await _storage.read(key: _accessKey);
    if (!publicPaths.contains(path) && access != null && access.isNotEmpty) {
      headers['Authorization'] = 'Bearer $access';
    }
    if (path == 'refresh') {
      final refresh = await _storage.read(key: _refreshKey);
      if (refresh != null) headers['Cookie'] = 'refresh_token=$refresh';
    }
    if (body != null) headers['Content-Type'] = 'application/json';
    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);
    final streamed =
        await _client.send(request).timeout(const Duration(seconds: 25));
    final response = await http.Response.fromStream(streamed);
    await _saveCookies(response.headers['set-cookie']);

    if (response.statusCode == 401 &&
        retry &&
        path != 'refresh' &&
        path != 'login') {
      final refresh = await _storage.read(key: _refreshKey);
      if (refresh != null) {
        final renewed = await _send('POST', 'refresh', body: {}, retry: false);
        if (renewed.statusCode >= 200 &&
            renewed.statusCode < 300 &&
            await _storage.read(key: _accessKey) != null) {
          return _send(method, path, body: body, query: query, retry: false);
        }
        if (renewed.statusCode == 401) await clearSession();
      }
    }
    return response;
  }

  Future<void> _saveCookies(String? raw) async {
    if (raw == null) return;
    for (final name in ['access_token', 'refresh_token']) {
      final match = RegExp('(?:^|,\\s*)$name=([^;,\\s]+)').firstMatch(raw);
      final value = match?.group(1);
      if (value != null && value.isNotEmpty) {
        await _storage.write(
          key: name == 'access_token' ? _accessKey : _refreshKey,
          value: value,
        );
      }
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> result = {};
    if (response.body.isNotEmpty) {
      try {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) result = json;
      } on FormatException {
        result = {'message': response.body};
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final nested = result['error'];
      final message = nested is String
          ? nested
          : (result['message'] ??
              result['detail'] ??
              'Request failed (${response.statusCode}).');
      throw ApiException(message.toString(), statusCode: response.statusCode);
    }
    return result;
  }

  void close() => _client.close();
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}
