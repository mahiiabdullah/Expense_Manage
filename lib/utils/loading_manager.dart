import 'package:flutter/material.dart';

class LoadingManager extends ChangeNotifier {
  final Map<String, bool> _loadingStates = {};
  final Map<String, String> _loadingMessages = {};

  bool isLoading(String key) => _loadingStates[key] ?? false;
  String? getLoadingMessage(String key) => _loadingMessages[key];

  void setLoading(String key, bool loading, [String? message]) {
    _loadingStates[key] = loading;
    if (message != null) {
      _loadingMessages[key] = message;
    } else {
      _loadingMessages.remove(key);
    }
    notifyListeners();
  }

  bool get hasAnyLoading => _loadingStates.values.any((loading) => loading);

  void clearAll() {
    _loadingStates.clear();
    _loadingMessages.clear();
    notifyListeners();
  }
}

/// Widget that shows loading overlay when needed
class LoadingOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String? message;

  const LoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      if (message != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          message!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Mixin to add loading state management
mixin LoadingStateMixin<T extends StatefulWidget> on State<T> {
  final LoadingManager _loadingManager = LoadingManager();

  LoadingManager get loadingManager => _loadingManager;

  bool isLoading([String? key]) {
    if (key != null) {
      return _loadingManager.isLoading(key);
    }
    return _loadingManager.hasAnyLoading;
  }

  void setLoading(bool loading, [String? key, String? message]) {
    _loadingManager.setLoading(key ?? 'default', loading, message);
  }

  @override
  void dispose() {
    _loadingManager.dispose();
    super.dispose();
  }
}
