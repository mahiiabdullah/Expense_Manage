import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userEmailKey = 'user_email';
  static const String _rememberMeKey = 'remember_me';
  
  bool _isLoggedIn = false;
  String? _userEmail;
  bool _isLoading = true;

  bool get isLoggedIn => _isLoggedIn;
  String? get userEmail => _userEmail;
  bool get isLoading => _isLoading;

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
    } catch (e) {
      _isLoggedIn = false;
      _userEmail = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));
      
      // For demo purposes, accept any valid email format with password length > 6
      if (email.contains('@') && password.length >= 6) {
        _isLoggedIn = true;
        _userEmail = email;
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userEmailKey, email);
        await prefs.setBool(_rememberMeKey, rememberMe);
        
        notifyListeners();
        return true;
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> loginDemo() async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      _isLoggedIn = true;
      _userEmail = 'demo@example.com';
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_userEmailKey, 'demo@example.com');
      await prefs.setBool(_rememberMeKey, false); // Demo mode doesn't remember
      
      notifyListeners();
    } catch (e) {
      // Handle error silently for demo
    }
  }

  Future<void> logout() async {
    try {
      _isLoggedIn = false;
      _userEmail = null;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_userEmailKey);
      await prefs.remove(_rememberMeKey);
      
      notifyListeners();
    } catch (e) {
      // Handle error silently
    }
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
