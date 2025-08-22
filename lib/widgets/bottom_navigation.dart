import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class BottomNavigation extends StatelessWidget {
  final String currentPath;

  const BottomNavigation({
    super.key,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _getCurrentIndex(),
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        elevation: 0,
        onTap: (index) => _onItemTapped(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.home),
            activeIcon: Icon(LucideIcons.home),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.plus),
            activeIcon: Icon(LucideIcons.plus),
            label: 'Add',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.receipt),
            activeIcon: Icon(LucideIcons.receipt),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.barChart3),
            activeIcon: Icon(LucideIcons.barChart3),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.users),
            activeIcon: Icon(LucideIcons.users),
            label: 'Groups',
          ),
        ],
      ),
    );
  }

  int _getCurrentIndex() {
    switch (currentPath) {
      case '/':
        return 0;
      case '/add':
        return 1;
      case '/transactions':
        return 2;
      case '/reports':
        return 3;
      case '/groups':
      case '/group-dashboard':
        return 4;
      default:
        return 0;
    }
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/add');
        break;
      case 2:
        context.go('/transactions');
        break;
      case 3:
        context.go('/reports');
        break;
      case 4:
        context.go('/group-dashboard');
        break;
    }
  }
}
