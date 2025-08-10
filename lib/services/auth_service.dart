import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/error_handler.dart';

class AuthService extends ChangeNotifier {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userEmailKey = 'user_email';
  static const String _rememberMeKey = 'remember_me';
  
  bool _isLoggedIn = false;
  String? _userEmail;
  bool _isLoading = true;
  AppError? _lastError;
  bool _isOperationInProgress = false;

  bool get isLoggedIn => _isLoggedIn;
  String? get userEmail => _userEmail;
  bool get isLoading => _isLoading;
  AppError? get lastError => _lastError;
  bool get isOperationInProgress => _isOperationInProgress;

  AuthService() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
      _userEmail = prefs.getString(_userEmailKey);
      
      // If remember me was not checked, clear the login state
      final rememberMe = prefs.getBool(_rememberMeKey) ?? false;
      if (!rememberMe) {
        _isLoggedIn = false;
        _userEmail = null;
      }
      _lastError = null;
    } catch (e) {
      _isLoggedIn = false;
      _userEmail = null;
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
      // Validate input
      if (email.trim().isEmpty) {
        throw Exception('Email is required');
      }
      if (!email.contains('@') || !email.contains('.')) {
        throw Exception('Please enter a valid email address');
      }
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));
      
      // For demo purposes, accept any valid email format with password length >= 6
      _isLoggedIn = true;
      _userEmail = email.trim().toLowerCase();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_userEmailKey, _userEmail!);
      await prefs.setBool(_rememberMeKey, rememberMe);
      
      return true;
    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: e.toString().contains('Exception:') 
            ? e.toString().replaceAll('Exception: ', '')
            : 'Login failed. Please check your credentials and try again.',
        type: ErrorType.authentication,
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
      
      _isLoggedIn = true;
      _userEmail = 'demo@example.com';
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_userEmailKey, 'demo@example.com');
      await prefs.setBool(_rememberMeKey, false); // Demo mode doesn't remember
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

  Future<void> logout() async {
    if (_isOperationInProgress) return;

    _isOperationInProgress = true;
    _lastError = null;
    notifyListeners();

    try {
      _isLoggedIn = false;
      _userEmail = null;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_userEmailKey);
      await prefs.remove(_rememberMeKey);
    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Failed to logout completely. Please try again.',
        type: ErrorType.storage,
      );
      if (kDebugMode) {
        debugPrint('Logout error: $e');
      }
      // Even if there's an error saving to storage, we still want to logout in memory
      _isLoggedIn = false;
      _userEmail = null;
    } finally {
      _isOperationInProgress = false;
      notifyListeners();
    }
  }

  /// Clear last error
  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  String get displayName {
    if (_userEmail == null) return 'Guest';
    if (_userEmail == 'demo@example.com') return 'Demo User';
    
    // Extract name from email (before @)
    final emailParts = _userEmail!.split('@');
    if (emailParts.isNotEmpty) {
      final name = emailParts[0];
      // Capitalize first letter
      return name.isNotEmpty 
          ? '${name[0].toUpperCase()}${name.substring(1)}'
          : 'User';
    }
    
    return 'User';
  }

  bool get isDemoMode => _userEmail == 'demo@example.com';
}
