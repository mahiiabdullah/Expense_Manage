import 'package:flutter/material.dart';
import 'bottom_navigation.dart';

class AppLayout extends StatelessWidget {
  final String title;
  final Widget child;
  final bool showBackButton;
  final String currentPath;
  final List<Widget>? actions;

  const AppLayout({
    super.key,
    required this.title,
    required this.child,
    required this.currentPath,
    this.showBackButton = false,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        actions: actions,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: child,
        ),
      ),
      bottomNavigationBar: BottomNavigation(currentPath: currentPath),
    );
  }
}
