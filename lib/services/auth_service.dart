import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _api;

  AuthService({ApiClient? api}) : _api = api ?? ApiClient();

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    final result = AuthResult.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
    await _persistSession(result);
    return result;
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? cityId,
  }) async {
    final data = await _api.post(
      '/auth/register',
      body: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        'phone': (phone ?? '').trim().isEmpty ? null : phone!.trim(),
        'cityId': cityId ?? 'hyd-in',
        'preferredLanguage': 'en',
        'privacyConsent': true,
      },
    );
    final result = AuthResult.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
    await _persistSession(result);
    return result;
  }

  Future<UserProfile> fetchCurrentUser() async {
    final data = await _api.get('/auth/me');
    final profile = UserProfile.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      ApiClient.userStorageKey,
      jsonEncode(profile.toJson()),
    );
    return profile;
  }

  Future<UserProfile?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ApiClient.userStorageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> getToken() => _api.getToken();

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiClient.tokenStorageKey);
    await prefs.remove(ApiClient.userStorageKey);
  }

  Future<void> _persistSession(AuthResult result) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiClient.tokenStorageKey, result.token);
    await prefs.setString(
      ApiClient.userStorageKey,
      jsonEncode(result.user.toJson()),
    );
  }
}
