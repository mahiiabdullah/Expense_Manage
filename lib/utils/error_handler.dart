import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

enum ErrorType {
  network,
  database,
  validation,
  authentication,
  storage,
  general,
}

class AppError {
  final String message;
  final String? details;
  final ErrorType type;
  final dynamic originalError;

  AppError({
    required this.message,
    this.details,
    this.type = ErrorType.general,
    this.originalError,
  });

  @override
  String toString() {
    if (kDebugMode) {
      return 'AppError: $message${details != null ? ' - $details' : ''}${originalError != null ? ' (Original: $originalError)' : ''}';
    }
    return message;
  }
}

class ErrorHandler {
  static const Map<ErrorType, String> _defaultMessages = {
    ErrorType.network: 'Network connection failed. Please check your internet connection.',
    ErrorType.database: 'Database error occurred. Please try again.',
    ErrorType.validation: 'Invalid input provided.',
    ErrorType.authentication: 'Authentication failed. Please try again.',
    ErrorType.storage: 'Storage error occurred. Please try again.',
    ErrorType.general: 'An unexpected error occurred.',
  };

  static const Map<ErrorType, IconData> _errorIcons = {
    ErrorType.network: Icons.wifi_off,
    ErrorType.database: Icons.storage,
    ErrorType.validation: Icons.error,
    ErrorType.authentication: Icons.lock,
    ErrorType.storage: Icons.folder_off,
    ErrorType.general: Icons.error_outline,
  };

  /// Handles errors and shows appropriate user feedback
  static Future<void> handleError(
    BuildContext context,
    dynamic error, {
    String? customMessage,
    ErrorType? errorType,
    bool showDialog = true,
    bool showSnackBar = false,
  }) async {
    late AppError appError;

    if (error is AppError) {
      appError = error;
    } else {
      // Convert generic errors to AppError
      final type = errorType ?? _determineErrorType(error);
      appError = AppError(
        message: customMessage ?? _getDefaultMessage(type, error),
        type: type,
        originalError: error,
        details: error.toString(),
      );
    }

    // Log error in debug mode
    if (kDebugMode) {
      debugPrint('Error handled: $appError');
    }

    if (!context.mounted) return;

    if (showDialog) {
      await _showErrorDialog(context, appError);
    } else if (showSnackBar) {
      _showErrorSnackBar(context, appError);
    }
  }

  /// Shows error dialog with retry option
  static Future<bool> showErrorDialog(
    BuildContext context,
    AppError error, {
    bool showRetry = false,
    VoidCallback? onRetry,
  }) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          _errorIcons[error.type] ?? Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
          size: 32,
        ),
        title: Text(_getErrorTitle(error.type)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(error.message),
            if (kDebugMode && error.details != null) ...[
              const SizedBox(height: 8),
              Text(
                'Details: ${error.details}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('OK'),
          ),
          if (showRetry && onRetry != null)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
                onRetry();
              },
              child: const Text('Retry'),
            ),
        ],
      ),
    ) ?? false;
  }

  /// Shows error snack bar
  static void showErrorSnackBar(
    BuildContext context,
    AppError error, {
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    _showErrorSnackBar(context, error, duration: duration, action: action);
  }

  /// Shows success message
  static void showSuccessMessage(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Creates AppError from exception
  static AppError createError(
    dynamic error, {
    String? message,
    ErrorType? type,
  }) {
    final errorType = type ?? _determineErrorType(error);
    return AppError(
      message: message ?? _getDefaultMessage(errorType, error),
      type: errorType,
      originalError: error,
      details: error.toString(),
    );
  }

  // Private helper methods
  static Future<void> _showErrorDialog(BuildContext context, AppError error) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          _errorIcons[error.type] ?? Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
          size: 32,
        ),
        title: Text(_getErrorTitle(error.type)),
        content: Text(error.message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static void _showErrorSnackBar(
    BuildContext context,
    AppError error, {
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _errorIcons[error.type] ?? Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(error.message)),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: action,
      ),
    );
  }

  static ErrorType _determineErrorType(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('network') || 
        errorString.contains('connection') ||
        errorString.contains('timeout')) {
      return ErrorType.network;
    }
    
    if (errorString.contains('database') || 
        errorString.contains('sql') ||
        errorString.contains('storage')) {
      return ErrorType.database;
    }
    
    if (errorString.contains('auth') || 
        errorString.contains('permission')) {
      return ErrorType.authentication;
    }
    
    if (errorString.contains('format') || 
        errorString.contains('invalid') ||
        errorString.contains('validation')) {
      return ErrorType.validation;
    }

    return ErrorType.general;
  }

  static String _getDefaultMessage(ErrorType type, dynamic error) {
    return _defaultMessages[type] ?? 'An unexpected error occurred.';
  }

  static String _getErrorTitle(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return 'Connection Error';
      case ErrorType.database:
        return 'Data Error';
      case ErrorType.validation:
        return 'Invalid Input';
      case ErrorType.authentication:
        return 'Authentication Error';
      case ErrorType.storage:
        return 'Storage Error';
      case ErrorType.general:
        return 'Error';
    }
  }
}

/// Mixin to add error handling capabilities to widgets
mixin ErrorHandlerMixin<T extends StatefulWidget> on State<T> {
  void handleError(
    dynamic error, {
    String? customMessage,
    ErrorType? errorType,
    bool showDialog = true,
    bool showSnackBar = false,
  }) {
    if (mounted) {
      ErrorHandler.handleError(
        context,
        error,
        customMessage: customMessage,
        errorType: errorType,
        showDialog: showDialog,
        showSnackBar: showSnackBar,
      );
    }
  }

  void showSuccess(String message) {
    if (mounted) {
      ErrorHandler.showSuccessMessage(context, message);
    }
  }

  Future<bool> showErrorWithRetry(
    AppError error,
    VoidCallback onRetry,
  ) async {
    if (mounted) {
      return await ErrorHandler.showErrorDialog(
        context,
        error,
        showRetry: true,
        onRetry: onRetry,
      );
    }
    return false;
  }
}

/// Extension to add error handling to BuildContext
extension ErrorHandlerExtension on BuildContext {
  void showError(
    dynamic error, {
    String? customMessage,
    ErrorType? errorType,
    bool showDialog = true,
    bool showSnackBar = false,
  }) {
    ErrorHandler.handleError(
      this,
      error,
      customMessage: customMessage,
      errorType: errorType,
      showDialog: showDialog,
      showSnackBar: showSnackBar,
    );
  }

  void showSuccess(String message) {
    ErrorHandler.showSuccessMessage(this, message);
  }
}
