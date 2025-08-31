import 'package:flutter/foundation.dart';
import '../services/supabase_auth_service.dart';

// This is a simple bridge to the new SupabaseAuthService
// to maintain compatibility with existing code

class AuthService extends ChangeNotifier {
  final SupabaseAuthService _supabaseAuth = SupabaseAuthService();
  
  // State variables
  bool _isLoading = false;
  String? _lastError;
  
  // Delegate to SupabaseAuthService
  bool get isLoggedIn => _supabaseAuth.isAuthenticated;
  String? get userEmail => _supabaseAuth.currentUser?.email;
  String get displayName => _supabaseAuth.currentUser?.userMetadata?['name'] ?? 'Guest';
  bool get isDemoMode => userEmail == 'demo@example.com';
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;
  bool get isOperationInProgress => _isLoading;
  
  // Additional getter for compatibility
  dynamic get currentUser => _supabaseAuth.currentUser;

  AuthService() {
    // Listen to supabase auth changes
    _supabaseAuth.authStateChanges.listen((_) {
      notifyListeners();
    });
  }

  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      await _supabaseAuth.login(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) print('Login error: $e');
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String firstName,
    required String lastName,
  }) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      await _supabaseAuth.register(
        name: '$firstName $lastName',
        email: email, 
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) print('Register error: $e');
      return false;
    }
  }

  Future<void> loginDemo() async {
    // For demo purposes, use a test email
    await login('demo@example.com', 'demo123');
  }

  Future<bool> updateProfile({String? firstName, String? lastName}) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      if (firstName != null || lastName != null) {
        final name = '${firstName ?? ''} ${lastName ?? ''}'.trim();
        await _supabaseAuth.updateProfile(name: name);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) print('Update profile error: $e');
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      await _supabaseAuth.changePassword(newPassword: newPassword);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) print('Change password error: $e');
      return false;
    }
  }

  Future<bool> requestPasswordReset(String email) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      await _supabaseAuth.resetPassword(email: email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) print('Password reset error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _supabaseAuth.logout();
    } catch (e) {
      if (kDebugMode) print('Logout error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }
}
