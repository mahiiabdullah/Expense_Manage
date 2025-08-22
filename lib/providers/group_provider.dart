import 'package:flutter/material.dart';
import '../models/expense_group.dart';
import '../services/group_service.dart';
import '../services/auth_service.dart';

class GroupProvider extends ChangeNotifier {
  final GroupService _groupService = GroupService();
  final AuthService _authService = AuthService();

  List<ExpenseGroup> _groups = [];
  List<GroupExpense> _selectedGroupExpenses = [];
  List<GroupNotification> _notifications = [];
  List<UserBalance> _selectedGroupBalances = [];
  ExpenseGroup? _selectedGroup;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<ExpenseGroup> get groups => _groups;
  List<GroupExpense> get selectedGroupExpenses => _selectedGroupExpenses;
  List<GroupNotification> get notifications => _notifications;
  List<UserBalance> get selectedGroupBalances => _selectedGroupBalances;
  ExpenseGroup? get selectedGroup => _selectedGroup;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void initialize() {
    _subscribeToStreams();
    loadUserGroups();
    loadNotifications();
  }

  void _subscribeToStreams() {
    _groupService.groupsStream.listen((groups) {
      _groups = groups;
      notifyListeners();
    });

    _groupService.expensesStream.listen((expenses) {
      _selectedGroupExpenses = expenses;
      notifyListeners();
    });

    _groupService.notificationsStream.listen((notifications) {
      _notifications = notifications;
      notifyListeners();
    });

    _groupService.balancesStream.listen((balances) {
      _selectedGroupBalances = balances;
      notifyListeners();
    });
  }

  // Group Management
  Future<void> createGroup({
    required String name,
    required String description,
    String color = '#2196F3',
  }) async {
    try {
      _isLoading = true;
      clearError();
      notifyListeners();

      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _groupService.createGroup(
        name: name,
        description: description,
        adminId: currentUser.id,
        color: color,
      );

      // Success handled by stream updates
    } catch (e) {
      _setError(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMemberToGroup({
    required String groupId,
    required String email,
    required String name,
  }) async {
    try {
      _isLoading = true;
      clearError();
      notifyListeners();

      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _groupService.addMemberToGroup(
        groupId: groupId,
        email: email,
        name: name,
        adminId: currentUser.id,
      );

      // Success handled by stream updates
    } catch (e) {
      _setError(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeMemberFromGroup({
    required String groupId,
    required String memberUserId,
  }) async {
    try {
      _isLoading = true;
      clearError();
      notifyListeners();

      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _groupService.removeMemberFromGroup(
        groupId: groupId,
        memberUserId: memberUserId,
        adminId: currentUser.id,
      );

      // Success handled by stream updates
    } catch (e) {
      _setError(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Expense Management
  Future<void> addExpense({
    required String groupId,
    required String title,
    String? description,
    required double amount,
    required String category,
    required ExpenseType type,
    List<String>? specificUserIds,
    DateTime? date,
  }) async {
    try {
      _isLoading = true;
      clearError();
      notifyListeners();

      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _groupService.addExpense(
        groupId: groupId,
        addedBy: currentUser.id,
        title: title,
        description: description,
        amount: amount,
        category: category,
        type: type,
        specificUserIds: specificUserIds,
        date: date,
      );

      // Success handled by stream updates
    } catch (e) {
      _setError(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> settleExpense({
    required String groupId,
    required String expenseId,
    required double amount,
  }) async {
    try {
      _isLoading = true;
      clearError();
      notifyListeners();

      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _groupService.settleExpense(
        groupId: groupId,
        expenseId: expenseId,
        userId: currentUser.id,
        amount: amount,
      );

      // Success handled by stream updates
    } catch (e) {
      _setError(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Data Loading
  Future<void> loadUserGroups() async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) return;

      final userGroups = _groupService.getUserGroups(currentUser.id);
      _groups = userGroups;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> loadGroupExpenses(String groupId) async {
    try {
      _isLoading = true;
      clearError();
      notifyListeners();

      final expenses = _groupService.getGroupExpenses(groupId);
      _selectedGroupExpenses = expenses;
      
      final balances = _groupService.getGroupBalances(groupId);
      _selectedGroupBalances = balances;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadNotifications() async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) return;

      final userNotifications = _groupService.getUserNotifications(currentUser.id);
      _notifications = userNotifications;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  void selectGroup(String groupId) {
    _selectedGroup = _groupService.getGroup(groupId);
    if (_selectedGroup != null) {
      loadGroupExpenses(groupId);
    }
    notifyListeners();
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _groupService.markNotificationAsRead(notificationId);
      await loadNotifications();
    } catch (e) {
      _setError(e.toString());
    }
  }

  UserBalance? getCurrentUserBalance(String groupId) {
    final currentUser = _authService.currentUser;
    if (currentUser == null) return null;
    
    return _groupService.getUserBalance(groupId, currentUser.id);
  }

  int get unreadNotificationsCount {
    return _notifications.where((n) => !n.isRead).length;
  }

  @override
  void dispose() {
    _groupService.dispose();
    super.dispose();
  }
}
