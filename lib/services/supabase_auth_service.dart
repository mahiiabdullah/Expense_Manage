import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class SupabaseAuthService {
  static final SupabaseAuthService _instance = SupabaseAuthService._internal();
  factory SupabaseAuthService() => _instance;
  SupabaseAuthService._internal();

  final SupabaseService _supabase = SupabaseService();

  // Auth state getters
  User? get currentUser => _supabase.currentUser;
  bool get isAuthenticated => _supabase.isAuthenticated;
  
  // Auth state stream
  Stream<AuthState> get authStateChanges => 
      Supabase.instance.client.auth.onAuthStateChange;

  /// Register a new user
  Future<Map<String, dynamic>> register({
    required String name,
    required String email, 
    required String password,
  }) async {
    try {
      final response = await _supabase.register(
        email: email,
        password: password,
        name: name,
      );

      if (response.user != null) {
        return {
          'success': true,
          'user': {
            'id': response.user!.id,
            'email': response.user!.email,
            'name': name,
          },
          'message': 'Registration successful',
        };
      } else {
        return {
          'success': false,
          'message': 'Registration failed',
        };
      }
    } on AuthException catch (e) {
      return {
        'success': false,
        'message': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  /// Login user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.login(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Get user profile
        final profile = await _supabase.getUserProfile();
        
        return {
          'success': true,
          'user': {
            'id': response.user!.id,
            'email': response.user!.email,
            'name': profile?['name'] ?? 'User',
          },
          'message': 'Login successful',
        };
      } else {
        return {
          'success': false,
          'message': 'Login failed',
        };
      }
    } on AuthException catch (e) {
      return {
        'success': false,
        'message': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  /// Logout user
  Future<Map<String, dynamic>> logout() async {
    try {
      await _supabase.logout();
      return {
        'success': true,
        'message': 'Logged out successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Logout failed: ${e.toString()}',
      };
    }
  }

  /// Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    try {
      if (!isAuthenticated) return null;
      
      final profile = await _supabase.getUserProfile();
      return profile;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  /// Update user profile
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    String? email,
  }) async {
    try {
      if (!isAuthenticated) {
        return {
          'success': false,
          'message': 'User not authenticated',
        };
      }

      // Update profile in database
      await Supabase.instance.client
          .from('profiles')
          .update({
            'name': name,
            if (email != null) 'email': email,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', currentUser!.id);

      // Update email in auth if provided
      if (email != null && email != currentUser!.email) {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(email: email),
        );
      }

      return {
        'success': true,
        'message': 'Profile updated successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update profile: ${e.toString()}',
      };
    }
  }

  /// Reset password
  Future<Map<String, dynamic>> resetPassword({required String email}) async {
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      return {
        'success': true,
        'message': 'Password reset email sent',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send reset email: ${e.toString()}',
      };
    }
  }

  /// Change password
  Future<Map<String, dynamic>> changePassword({
    required String newPassword,
  }) async {
    try {
      if (!isAuthenticated) {
        return {
          'success': false,
          'message': 'User not authenticated',
        };
      }

      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      return {
        'success': true,
        'message': 'Password changed successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to change password: ${e.toString()}',
      };
    }
  }

  /// Delete account
  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      if (!isAuthenticated) {
        return {
          'success': false,
          'message': 'User not authenticated',
        };
      }

      // Delete user data (this would need proper cascade deletes)
      await Supabase.instance.client
          .from('profiles')
          .delete()
          .eq('id', currentUser!.id);

      // Note: Supabase doesn't have a direct delete user API for security
      // You would typically disable the user or mark for deletion
      await logout();

      return {
        'success': true,
        'message': 'Account deletion initiated',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to delete account: ${e.toString()}',
      };
    }
  }

  /// Check if user is verified
  bool get isEmailVerified => currentUser?.emailConfirmedAt != null;

  /// Resend verification email
  Future<Map<String, dynamic>> resendVerificationEmail() async {
    try {
      if (!isAuthenticated) {
        return {
          'success': false,
          'message': 'User not authenticated',
        };
      }

      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: currentUser!.email!,
      );

      return {
        'success': true,
        'message': 'Verification email sent',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send verification email: ${e.toString()}',
      };
    }
  }
}
