import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  UserProfile? _user;
  bool _initialized = false;
  bool _loading = false;
  String? _error;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  UserProfile? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get initialized => _initialized;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> bootstrap() async {
    try {
      final token = await _authService.getToken();
      if (token != null && token.isNotEmpty) {
        _user = await _authService.getCachedUser();
        try {
          _user = await _authService.fetchCurrentUser();
        } on ApiException catch (e) {
          if (e.statusCode == 401 || e.statusCode == 403) {
            await _authService.logout();
            _user = null;
          }
        } catch (_) {
          // Keep cached user when temporarily offline
        }
      }
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _authService.login(email: email, password: password);
      _user = result.user;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? cityId,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        cityId: cityId,
      );
      _user = result.user;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
