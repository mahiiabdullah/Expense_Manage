import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/error_handler.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userDataKey = 'user_data';
  static const String _tokensKey = 'auth_tokens';
  
  bool _isLoggedIn = false;
  User? _currentUser;
  AuthTokens? _tokens;
  bool _isLoading = true;
  AppError? _lastError;
  bool _isOperationInProgress = false;

  bool get isLoggedIn => _isLoggedIn;
  User? get currentUser => _currentUser;
  AuthTokens? get tokens => _tokens;
  bool get isLoading => _isLoading;
  AppError? get lastError => _lastError;
  bool get isOperationInProgress => _isOperationInProgress;

  // Legacy getters for backward compatibility
  String? get userEmail => _currentUser?.email;
  String get displayName => _currentUser?.displayName ?? 'Guest';
  bool get isDemoMode => _currentUser?.email == 'demo@example.com';

  AuthService() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
      
      if (_isLoggedIn) {
        // Load user data
        final userJson = prefs.getString(_userDataKey);
        if (userJson != null) {
          final userData = Map<String, dynamic>.from(
            await compute(_parseJson, userJson)
          );
          _currentUser = User.fromJson(userData);
        }

        // Load tokens
        final tokensJson = prefs.getString(_tokensKey);
        if (tokensJson != null) {
          final tokensData = Map<String, dynamic>.from(
            await compute(_parseJson, tokensJson)
          );
          _tokens = AuthTokens.fromJson(tokensData);
          
          // Check if token is expired
          if (_tokens?.isExpired == true) {
            await _refreshTokens();
          }
        }

        // If no valid user or tokens, logout
        if (_currentUser == null || _tokens == null) {
          await _clearAuthData();
        }
      }
      
      _lastError = null;
    } catch (e) {
      _isLoggedIn = false;
      _currentUser = null;
      _tokens = null;
      _lastError = ErrorHandler.createError(
        e,
        message: 'Failed to load authentication state',
        type: ErrorType.storage,
      );
      if (kDebugMode) {
        debugPrint('Auth state load error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    if (_isOperationInProgress) return false;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      final request = LoginRequest(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );

      final response = await ApiService.login(request);
      
      if (!response.success) {
        _lastError = ErrorHandler.createError(
          Exception(response.error),
          message: response.error ?? 'Login failed',
          type: ErrorType.authentication,
        );
        return false;
      }

      final loginData = response.data!;
      _currentUser = loginData.user;
      _tokens = loginData.tokens;
      _isLoggedIn = true;
      
      await _saveAuthData(rememberMe);
      return true;

    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Login failed. Please check your connection and try again.',
        type: ErrorType.network,
      );
      return false;
    } finally {
      _isOperationInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String firstName,
    required String lastName,
  }) async {
    if (_isOperationInProgress) return false;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      final request = RegisterRequest(
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        firstName: firstName,
        lastName: lastName,
      );

      final response = await ApiService.register(request);
      
      if (!response.success) {
        _lastError = ErrorHandler.createError(
          Exception(response.error),
          message: response.error ?? 'Registration failed',
          type: ErrorType.authentication,
        );
        return false;
      }

      final loginData = response.data!;
      _currentUser = loginData.user;
      _tokens = loginData.tokens;
      _isLoggedIn = true;
      
      await _saveAuthData(false); // Don't remember by default for new accounts
      return true;

    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Registration failed. Please check your connection and try again.',
        type: ErrorType.network,
      );
      return false;
    } finally {
      _isOperationInProgress = false;
      notifyListeners();
    }
  }

  Future<void> loginDemo() async {
    if (_isOperationInProgress) return;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      final now = DateTime.now();
      _currentUser = User(
        id: 'demo-user-id',
        email: 'demo@example.com',
        firstName: 'Demo',
        lastName: 'User',
        createdAt: now,
        updatedAt: now,
        isEmailVerified: true,
      );
      
      _tokens = AuthTokens(
        accessToken: 'demo-access-token',
        refreshToken: 'demo-refresh-token',
        expiresAt: now.add(const Duration(hours: 24)),
      );
      
      _isLoggedIn = true;
      await _saveAuthData(false); // Don't remember demo mode
      
    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Failed to start demo mode',
        type: ErrorType.general,
      );
      if (kDebugMode) {
        debugPrint('Demo login error: $e');
      }
    } finally {
      _isOperationInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
  }) async {
    if (_isOperationInProgress || !_isLoggedIn || _tokens == null) return false;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      final request = UpdateProfileRequest(
        firstName: firstName,
        lastName: lastName,
      );

      final response = await ApiService.updateProfile(_tokens!.accessToken, request);
      
      if (!response.success) {
        _lastError = ErrorHandler.createError(
          Exception(response.error),
          message: response.error ?? 'Failed to update profile',
          type: ErrorType.general,
        );
        return false;
      }

      _currentUser = response.data!;
      await _saveAuthData(true); // Preserve current remember setting
      return true;

    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Failed to update profile. Please try again.',
        type: ErrorType.network,
      );
      return false;
    } finally {
      _isOperationInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (_isOperationInProgress || !_isLoggedIn || _tokens == null) return false;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      final request = ChangePasswordRequest(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      final response = await ApiService.changePassword(_tokens!.accessToken, request);
      
      if (!response.success) {
        _lastError = ErrorHandler.createError(
          Exception(response.error),
          message: response.error ?? 'Failed to change password',
          type: ErrorType.general,
        );
        return false;
      }

      // Password changed successfully, user needs to login again
      await logout();
      return true;

    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Failed to change password. Please try again.',
        type: ErrorType.network,
      );
      return false;
    } finally {
      _isOperationInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> requestPasswordReset(String email) async {
    if (_isOperationInProgress) return false;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      final response = await ApiService.requestPasswordReset(email);
      
      if (!response.success) {
        _lastError = ErrorHandler.createError(
          Exception(response.error),
          message: response.error ?? 'Failed to send reset email',
          type: ErrorType.general,
        );
        return false;
      }

      return true;

    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Failed to send reset email. Please try again.',
        type: ErrorType.network,
      );
      return false;
    } finally {
      _isOperationInProgress = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_isOperationInProgress) return;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      // Call API to invalidate tokens
      if (_tokens != null) {
        await ApiService.logout(_tokens!.accessToken);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Logout API error: $e');
      }
    }

    // Clear local data regardless of API call result
    await _clearAuthData();
    _isOperationInProgress = false;
    notifyListeners();
  }

  Future<void> _refreshTokens() async {
    if (_tokens?.refreshToken == null) return;

    try {
      final response = await ApiService.refreshToken(_tokens!.refreshToken);
      
      if (response.success) {
        _tokens = response.data!;
        await _saveAuthData(true);
      } else {
        // Refresh failed, logout user
        await _clearAuthData();
      }
    } catch (e) {
      await _clearAuthData();
    }
  }

  Future<void> _saveAuthData(bool rememberMe) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (rememberMe && _currentUser != null && _tokens != null) {
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userDataKey, await compute(_encodeJson, _currentUser!.toJson()));
        await prefs.setString(_tokensKey, await compute(_encodeJson, _tokens!.toJson()));
      } else {
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.remove(_userDataKey);
        await prefs.remove(_tokensKey);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to save auth data: $e');
      }
    }
  }

  Future<void> _clearAuthData() async {
    try {
      _isLoggedIn = false;
      _currentUser = null;
      _tokens = null;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_userDataKey);
      await prefs.remove(_tokensKey);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to clear auth data: $e');
      }
    }
  }

  /// Clear last error
  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  // Check if tokens need refresh
  bool get needsTokenRefresh => _tokens?.isExpiringSoon == true;

  // Get authorization header for API calls
  String? get authorizationHeader => 
      _tokens != null ? 'Bearer ${_tokens!.accessToken}' : null;
}

// Helper functions for JSON parsing in isolates
Map<String, dynamic> _parseJson(String jsonString) {
  return Map<String, dynamic>.from(
    jsonDecode(jsonString) as Map
  );
}

String _encodeJson(Map<String, dynamic> data) {
  return jsonEncode(data);
}
