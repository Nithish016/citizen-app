import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  static const String tokenStorageKey = 'groundtruth_jwt_token';
  static const String userStorageKey = 'groundtruth_user_profile';

  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenStorageKey);
  }

  Future<Map<String, String>> _headers({bool includeJson = true}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (includeJson) {
      headers['Content-Type'] = 'application/json';
    }
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final base = Uri.parse('${AppConfig.apiBaseUrl}$cleanPath');
    if (query == null || query.isEmpty) return base;
    return base.replace(queryParameters: query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    try {
      final response = await _client
          .get(_uri(path, query), headers: await _headers(includeJson: false))
          .timeout(AppConfig.requestTimeout);
      return _decodeResponse(response);
    } on SocketException {
      throw const ApiException(
        'Cannot reach backend API. Check your internet connection.',
      );
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    }
  }

  Future<dynamic> post(String path, {Object? body}) async {
    try {
      final response = await _client
          .post(
            _uri(path),
            headers: await _headers(includeJson: true),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(AppConfig.requestTimeout);
      return _decodeResponse(response);
    } on SocketException {
      throw const ApiException(
        'Cannot reach backend API. Check your internet connection.',
      );
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    }
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    try {
      final response = await _client
          .patch(
            _uri(path),
            headers: await _headers(includeJson: true),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(AppConfig.requestTimeout);
      return _decodeResponse(response);
    } on SocketException {
      throw const ApiException(
        'Cannot reach backend API. Check your internet connection.',
      );
    }
  }

  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required String filePath,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri(path));
      final headers = await _headers(includeJson: false);
      request.headers.addAll(headers);
      request.fields.addAll(fields);
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));

      final streamed = await request.send().timeout(AppConfig.requestTimeout);
      final response = await http.Response.fromStream(streamed);
      return _decodeResponse(response);
    } on SocketException {
      throw const ApiException(
        'Cannot reach backend API. Check your internet connection.',
      );
    }
  }

  dynamic _decodeResponse(http.Response response) {
    Map<String, dynamic>? decoded;
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        } else {
          return raw;
        }
      } catch (_) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return response.body;
        }
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded != null && decoded.containsKey('data')) {
        return decoded['data'];
      }
      return decoded;
    }

    final message =
        decoded?['message']?.toString() ??
        decoded?['error']?.toString() ??
        'Request failed (HTTP ${response.statusCode})';
    throw ApiException(message, statusCode: response.statusCode);
  }
}
