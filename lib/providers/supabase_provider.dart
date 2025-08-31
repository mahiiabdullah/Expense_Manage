import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/supabase_auth_service.dart';
import '../models/expense_group.dart';

class SupabaseProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final SupabaseAuthService _authService = SupabaseAuthService();

  // Auth state
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Data state
  List<ExpenseGroup> _groups = [];
  List<GroupExpense> _expenses = [];
  List<Map<String, dynamic>> _notifications = [];

  // Getters
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _authService.isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ExpenseGroup> get groups => _groups;
  List<GroupExpense> get expenses => _expenses;
  List<Map<String, dynamic>> get notifications => _notifications;

  // Real-time subscriptions
  RealtimeChannel? _groupSubscription;
  RealtimeChannel? _notificationSubscription;

  SupabaseProvider() {
    _initializeAuthListener();
  }

  void _initializeAuthListener() {
    _authService.authStateChanges.listen((AuthState data) {
      _currentUser = data.session?.user;
      if (_currentUser != null) {
        _loadUserData();
        _subscribeToRealTimeUpdates();
      } else {
        _clearData();
        _unsubscribeFromRealTime();
      }
      notifyListeners();
    });
  }

  // Authentication methods

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final result = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      
      if (result['success']) {
        _clearError();
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Registration failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final result = await _authService.login(
        email: email,
        password: password,
      );
      
      if (result['success']) {
        _clearError();
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Login failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _clearData();
      _clearError();
    } catch (e) {
      _setError('Logout failed: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Data loading methods

  Future<void> _loadUserData() async {
    await Future.wait([
      loadGroups(),
      loadNotifications(),
    ]);
  }

  Future<void> loadGroups() async {
    try {
      final groupsData = await _supabaseService.getUserGroups();
      _groups = groupsData.map((data) {
        final groupData = data['groups'];
        return ExpenseGroup(
          id: groupData['id'],
          name: groupData['name'],
          description: groupData['description'] ?? '',
          color: groupData['color'] ?? '#2196F3',
          adminId: groupData['admin_id'],
          members: [], // Will be loaded separately if needed
          createdAt: DateTime.parse(groupData['created_at']),
          updatedAt: DateTime.parse(groupData['updated_at']),
          settings: GroupSettings.fromJson(groupData['settings'] ?? {}),
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load groups: ${e.toString()}');
    }
  }

  Future<void> loadGroupExpenses(String groupId) async {
    try {
      final expensesData = await _supabaseService.getGroupExpenses(groupId);
      _expenses = expensesData.map((data) {
        return GroupExpense(
          id: data['id'],
          groupId: data['group_id'],
          addedBy: data['added_by'],
          title: data['title'],
          description: data['description'],
          amount: data['amount'].toDouble(),
          category: data['category'],
          type: ExpenseType.values.firstWhere(
            (t) => t.toString().split('.').last == data['type'],
          ),
          date: DateTime.parse(data['date']),
          splits: (data['expense_splits'] as List? ?? []).map((split) {
            return ExpenseSplit(
              userId: split['user_id'],
              amount: split['amount'].toDouble(),
              paidAmount: split['paid_amount']?.toDouble() ?? 0.0,
              isPaid: split['is_paid'] ?? false,
            );
          }).toList(),
          createdAt: DateTime.parse(data['created_at']),
          updatedAt: DateTime.parse(data['updated_at']),
          isSettled: data['is_settled'] ?? false,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load expenses: ${e.toString()}');
    }
  }

  Future<void> loadNotifications() async {
    try {
      _notifications = await _supabaseService.getNotifications();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load notifications: ${e.toString()}');
    }
  }

  // Group management

  Future<bool> createGroup({
    required String name,
    required String description,
    required String color,
  }) async {
    _setLoading(true);
    try {
      await _supabaseService.createGroup(
        name: name,
        description: description,
        color: color,
      );
      await loadGroups();
      _clearError();
      return true;
    } catch (e) {
      _setError('Failed to create group: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addGroupMember({
    required String groupId,
    required String email,
  }) async {
    try {
      await _supabaseService.addGroupMember(
        groupId: groupId,
        email: email,
      );
      await loadGroups();
      _clearError();
      return true;
    } catch (e) {
      _setError('Failed to add member: ${e.toString()}');
      return false;
    }
  }

  // Expense management

  Future<bool> addExpense({
    required String groupId,
    required String title,
    String? description,
    required double amount,
    required String category,
    required ExpenseType type,
    required List<Map<String, dynamic>> splits,
  }) async {
    _setLoading(true);
    try {
      await _supabaseService.addExpense(
        groupId: groupId,
        title: title,
        description: description,
        amount: amount,
        category: category,
        type: type,
        splits: splits,
      );
      await loadGroupExpenses(groupId);
      _clearError();
      return true;
    } catch (e) {
      _setError('Failed to add expense: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Smart suggestions

  Future<List<Map<String, dynamic>>> getExpenseTemplates([String? category]) async {
    try {
      return await _supabaseService.getExpenseTemplates(category);
    } catch (e) {
      _setError('Failed to load templates: ${e.toString()}');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getAmountSuggestion({
    required String title,
    String? category,
    String? groupId,
  }) async {
    try {
      return await _supabaseService.getAmountSuggestion(
        title: title,
        category: category,
        groupId: groupId,
      );
    } catch (e) {
      _setError('Failed to get amount suggestion: ${e.toString()}');
      return null;
    }
  }

  // Real-time subscriptions

  void _subscribeToRealTimeUpdates() {
    if (_currentUser != null) {
      // Subscribe to notifications
      _notificationSubscription = _supabaseService.subscribeToNotifications(
        (notification) {
          _notifications.insert(0, notification);
          notifyListeners();
        },
      );
    }
  }

  void subscribeToGroup(String groupId) {
    _groupSubscription?.unsubscribe();
    _groupSubscription = _supabaseService.subscribeToGroup(
      groupId,
      (expense) {
        // Reload expenses for this group
        loadGroupExpenses(groupId);
      },
    );
  }

  void _unsubscribeFromRealTime() {
    _groupSubscription?.unsubscribe();
    _notificationSubscription?.unsubscribe();
    _groupSubscription = null;
    _notificationSubscription = null;
  }

  // Notification management

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _supabaseService.markNotificationAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        _notifications[index]['is_read'] = true;
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to mark notification as read: ${e.toString()}');
    }
  }

  // Helper methods

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _clearData() {
    _groups = [];
    _expenses = [];
    _notifications = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _unsubscribeFromRealTime();
    super.dispose();
  }
}
