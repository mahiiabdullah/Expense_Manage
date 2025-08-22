import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Real backend API service
/// Connects to the Node.js backend running on localhost:3000
class ApiService {
  // For Android Emulator use: http://10.0.2.2:3000/api
  // For iOS Simulator use: http://localhost:3000/api
  // For real device use your computer's IP: http://192.168.x.x:3000/api
  static const String _baseUrl = 'http://10.0.2.2:3000/api';
  
  static String? _token;
  
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }
  
  static Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    
    return headers;
  }
  
  static Future<void> _setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  static Future<void> _clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  /// Login user with email and password
  static Future<ApiResponse<LoginResponse>> login(LoginRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({
          'email': request.email,
          'password': request.password,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        await _setToken(data['data']['token']);
        
        // Convert backend user data to app User model
        final userData = data['data']['user'];
        final user = User(
          id: userData['id'] ?? userData['_id'],
          email: userData['email'],
          firstName: userData['name']?.split(' ').first ?? '',
          lastName: userData['name']?.split(' ').skip(1).join(' ') ?? '',
          createdAt: DateTime.parse(userData['createdAt'] ?? DateTime.now().toIso8601String()),
          updatedAt: DateTime.parse(userData['updatedAt'] ?? DateTime.now().toIso8601String()),
          isEmailVerified: userData['isEmailVerified'] ?? false,
        );
        
        final tokens = AuthTokens(
          accessToken: data['data']['token'],
          refreshToken: data['data']['token'], // Using same token for simplicity
          expiresAt: DateTime.now().add(Duration(days: 7)),
        );
        
        return ApiResponse.success(LoginResponse(
          user: user,
          tokens: tokens,
        ));
      } else {
        return ApiResponse.error(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      return ApiResponse.error('Connection failed. Please check if backend is running.');
    }
  }

  /// Register new user
  static Future<ApiResponse<LoginResponse>> register(RegisterRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register'),
        headers: _headers,
        body: jsonEncode({
          'name': '${request.firstName} ${request.lastName}',
          'email': request.email,
          'password': request.password,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201 && data['success']) {
        await _setToken(data['data']['token']);
        
        // Convert backend user data to app User model
        final userData = data['data']['user'];
        final user = User(
          id: userData['id'] ?? userData['_id'],
          email: userData['email'],
          firstName: userData['name']?.split(' ').first ?? '',
          lastName: userData['name']?.split(' ').skip(1).join(' ') ?? '',
          createdAt: DateTime.parse(userData['createdAt'] ?? DateTime.now().toIso8601String()),
          updatedAt: DateTime.parse(userData['updatedAt'] ?? DateTime.now().toIso8601String()),
          isEmailVerified: userData['isEmailVerified'] ?? false,
        );
        
        final tokens = AuthTokens(
          accessToken: data['data']['token'],
          refreshToken: data['data']['token'],
          expiresAt: DateTime.now().add(Duration(days: 7)),
        );
        
        return ApiResponse.success(LoginResponse(
          user: user,
          tokens: tokens,
        ));
      } else {
        return ApiResponse.error(data['message'] ?? 'Registration failed');
      }
    } catch (e) {
      return ApiResponse.error('Connection failed. Please check if backend is running.');
    }
  }

  /// Refresh authentication tokens
  static Future<ApiResponse<AuthTokens>> refreshToken(String refreshToken) async {
    try {
      // For now, return same token (backend would normally generate new tokens)
      if (_token != null) {
        final tokens = AuthTokens(
          accessToken: _token!,
          refreshToken: _token!,
          expiresAt: DateTime.now().add(Duration(days: 7)),
        );
        return ApiResponse.success(tokens);
      } else {
        return ApiResponse.error('No valid token found');
      }
    } catch (e) {
      return ApiResponse.error('Failed to refresh token');
    }
  }

  /// Get user profile
  static Future<ApiResponse<User>> getProfile(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/auth/me'),
        headers: _headers,
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        final userData = data['data'];
        final user = User(
          id: userData['id'] ?? userData['_id'],
          email: userData['email'],
          firstName: userData['name']?.split(' ').first ?? '',
          lastName: userData['name']?.split(' ').skip(1).join(' ') ?? '',
          createdAt: DateTime.parse(userData['createdAt'] ?? DateTime.now().toIso8601String()),
          updatedAt: DateTime.parse(userData['updatedAt'] ?? DateTime.now().toIso8601String()),
          isEmailVerified: userData['isEmailVerified'] ?? false,
        );
        
        return ApiResponse.success(user);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to fetch profile');
      }
    } catch (e) {
      return ApiResponse.error('Connection failed');
    }
  }

  /// Update user profile
  static Future<ApiResponse<User>> updateProfile(
    String accessToken,
    UpdateProfileRequest request,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/users/profile'),
        headers: _headers,
        body: jsonEncode({
          'name': '${request.firstName} ${request.lastName}',
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        final userData = data['data'];
        final user = User(
          id: userData['id'] ?? userData['_id'],
          email: userData['email'],
          firstName: userData['name']?.split(' ').first ?? '',
          lastName: userData['name']?.split(' ').skip(1).join(' ') ?? '',
          createdAt: DateTime.parse(userData['createdAt'] ?? DateTime.now().toIso8601String()),
          updatedAt: DateTime.parse(userData['updatedAt'] ?? DateTime.now().toIso8601String()),
          isEmailVerified: userData['isEmailVerified'] ?? false,
        );
        
        return ApiResponse.success(user);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      return ApiResponse.error('Connection failed');
    }
  }

  /// Change password
  static Future<ApiResponse<void>> changePassword(
    String accessToken,
    ChangePasswordRequest request,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/users/password'),
        headers: _headers,
        body: jsonEncode({
          'currentPassword': request.currentPassword,
          'newPassword': request.newPassword,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        await _clearToken(); // User needs to login again
        return ApiResponse.success(null);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to change password');
      }
    } catch (e) {
      return ApiResponse.error('Connection failed');
    }
  }

  /// Request password reset
  static Future<ApiResponse<void>> requestPasswordReset(String email) async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/auth/forgot-password'),
        headers: _headers,
        body: jsonEncode({'email': email}),
      );
      
      return ApiResponse.success(null); // Always return success for security
    } catch (e) {
      return ApiResponse.error('Failed to send reset email');
    }
  }

  /// Reset password with token
  static Future<ApiResponse<void>> resetPassword(
    String resetToken,
    String newPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/reset-password'),
        headers: _headers,
        body: jsonEncode({
          'token': resetToken,
          'password': newPassword,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(null);
      } else {
        return ApiResponse.error(data['message'] ?? 'Failed to reset password');
      }
    } catch (e) {
      return ApiResponse.error('Connection failed');
    }
  }

  /// Logout (invalidate tokens)
  static Future<ApiResponse<void>> logout(String accessToken) async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/auth/logout'),
        headers: _headers,
      );
      
      await _clearToken();
      return ApiResponse.success(null);
    } catch (e) {
      await _clearToken(); // Clear token anyway
      return ApiResponse.success(null);
    }
  }
}

/// API Response wrapper
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final int? statusCode;

  ApiResponse.success(this.data) 
    : success = true, error = null, statusCode = 200;
  
  ApiResponse.error(this.error, {this.statusCode = 400}) 
    : success = false, data = null;
}

/// Login response
class LoginResponse {
  final User user;
  final AuthTokens tokens;

  LoginResponse({
    required this.user,
    required this.tokens,
  });
}

/// Update profile request
class UpdateProfileRequest {
  final String? firstName;
  final String? lastName;

  UpdateProfileRequest({
    this.firstName,
    this.lastName,
  });

  Map<String, dynamic> toJson() {
    return {
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
    };
  }
}

/// Change password request
class ChangePasswordRequest {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'current_password': currentPassword,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
    };
  }
}
