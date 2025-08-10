// Error Handling Demo
// This file demonstrates the comprehensive error handling system

import 'package:flutter/material.dart';
import '../utils/error_handler.dart';
import '../utils/loading_manager.dart';
import '../widgets/error_widgets.dart';

class ErrorHandlingDemo extends StatefulWidget {
  const ErrorHandlingDemo({super.key});

  @override
  State<ErrorHandlingDemo> createState() => _ErrorHandlingDemoState();
}

class _ErrorHandlingDemoState extends State<ErrorHandlingDemo>
    with ErrorHandlerMixin, LoadingStateMixin {
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error Handling Demo'),
      ),
      body: LoadingOverlay(
        isLoading: isLoading(),
        message: 'Processing...',
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Error Handling Examples',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // Network Error Demo
            ElevatedButton(
              onPressed: () => _demonstrateNetworkError(),
              child: const Text('Simulate Network Error'),
            ),
            const SizedBox(height: 8),
            
            // Database Error Demo
            ElevatedButton(
              onPressed: () => _demonstrateDatabaseError(),
              child: const Text('Simulate Database Error'),
            ),
            const SizedBox(height: 8),
            
            // Validation Error Demo
            ElevatedButton(
              onPressed: () => _demonstrateValidationError(),
              child: const Text('Simulate Validation Error'),
            ),
            const SizedBox(height: 8),
            
            // Loading Demo
            ElevatedButton(
              onPressed: () => _demonstrateLoadingWithError(),
              child: const Text('Loading with Error'),
            ),
            const SizedBox(height: 8),
            
            // Success Demo
            ElevatedButton(
              onPressed: () => _demonstrateSuccess(),
              child: const Text('Show Success Message'),
            ),
            const SizedBox(height: 32),
            
            // Error Widget Example
            const Text(
              'Error Widget Example:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ErrorReportWidget(
              error: AppError(
                message: 'This is a sample error message for demonstration purposes.',
                type: ErrorType.general,
              ),
              onRetry: () {
                showSuccess('Retry button pressed!');
              },
              onDismiss: () {
                showSuccess('Error dismissed!');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _demonstrateNetworkError() {
    handleError(
      AppError(
        message: 'Unable to connect to server. Please check your internet connection.',
        type: ErrorType.network,
      ),
      showDialog: true,
    );
  }

  void _demonstrateDatabaseError() {
    handleError(
      AppError(
        message: 'Failed to save transaction to database.',
        type: ErrorType.database,
        details: 'SQLite error: table not found',
      ),
      showSnackBar: true,
    );
  }

  void _demonstrateValidationError() {
    handleError(
      'Please enter a valid email address',
      errorType: ErrorType.validation,
      showSnackBar: true,
      showDialog: false,
    );
  }

  void _demonstrateLoadingWithError() async {
    setLoading(true, 'loading', 'Simulating long operation...');
    
    await Future.delayed(const Duration(seconds: 2));
    
    setLoading(false);
    
    handleError(
      'Operation failed after timeout',
      errorType: ErrorType.general,
      showSnackBar: true,
    );
  }

  void _demonstrateSuccess() {
    showSuccess('Operation completed successfully!');
  }
}
