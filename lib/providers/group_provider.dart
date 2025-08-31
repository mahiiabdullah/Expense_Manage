import 'package:flutter/material.dart';
import '../models/expense_group.dart';
import '../models/balance.dart';
import '../services/supabase_auth_service.dart';

// Enhanced GroupProvider that provides balance functionality
// while maintaining compatibility with existing UI code
class GroupProvider extends ChangeNotifier {
  final SupabaseAuthService _authService = SupabaseAuthService();
  
  List<ExpenseGroup> _groups = [];
  List<GroupExpense> _selectedGroupExpenses = [];
  List<UserBalance> _balances = [];
  List<GroupNotification> _notifications = [];
  ExpenseGroup? _selectedGroup;
  bool _isLoading = false;
  String? _error;

  // Basic getters that existing UI expects
  List<ExpenseGroup> get groups => _groups;
  List<GroupExpense> get selectedGroupExpenses => _selectedGroupExpenses;
  ExpenseGroup? get selectedGroup => _selectedGroup;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get errorMessage => _error; // Alias for compatibility
  List<UserBalance> get balances => _balances;
  List<GroupNotification> get notifications => _notifications;

  // Computed getters for balance functionality
  List<GroupExpense> get recentExpenses {
    final sorted = [..._selectedGroupExpenses];
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(10).toList();
  }

  double get totalOwed {
    final currentUserId = _authService.currentUser?.id;
    if (currentUserId == null) return 0.0;
    
    return _balances
        .where((balance) => balance.userId == currentUserId && balance.balance < 0)
        .fold(0.0, (sum, balance) => sum + balance.balance.abs());
  }

  double get totalOwedToMe {
    final currentUserId = _authService.currentUser?.id;
    if (currentUserId == null) return 0.0;
    
    return _balances
        .where((balance) => balance.userId == currentUserId && balance.balance > 0)
        .fold(0.0, (sum, balance) => sum + balance.balance);
  }

  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;
  
  // Selected group balances for the currently selected group
  List<UserBalance> get selectedGroupBalances {
    if (_selectedGroup == null) return [];
    return _balances.where((balance) => balance.groupId == _selectedGroup!.id).toList();
  }

  GroupProvider() {
    // Initialize with empty data to prevent crashes
    _initializeEmptyData();
  }

  void _initializeEmptyData() {
    _groups = [];
    _selectedGroupExpenses = [];
    _selectedGroup = null;
    _balances = [];
    _notifications = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  // Stub methods that existing UI might call
  Future<void> initialize() async {
    if (!_authService.isAuthenticated) return;
    
    try {
      _isLoading = true;
      notifyListeners();
      
      // Load initial data
      await loadUserGroups();
      await _loadUserBalances();
      
    } catch (e) {
      _error = e.toString();
      debugPrint('GroupProvider initialization error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Balance calculation methods
  double getCurrentUserBalance([String? groupId]) {
    final currentUserId = _authService.currentUser?.id;
    if (currentUserId == null) return 0.0;
    
    if (groupId != null) {
      // Return balance for specific group
      final groupBalance = _balances.firstWhere(
        (balance) => balance.userId == currentUserId && balance.groupId == groupId,
        orElse: () => UserBalance(
          userId: currentUserId,
          groupId: groupId,
          balance: 0.0,
          oweBreakdown: {},
        ),
      );
      return groupBalance.balance;
    } else {
      // Return total balance across all groups
      return _balances
          .where((balance) => balance.userId == currentUserId)
          .fold(0.0, (sum, balance) => sum + balance.balance);
    }
  }

  // For UI compatibility - return Balance object instead of double
  Balance? getCurrentUserBalanceObject([String? groupId]) {
    final balanceAmount = getCurrentUserBalance(groupId);
    if (balanceAmount >= 0) {
      return Balance(income: balanceAmount, expense: 0.0);
    } else {
      return Balance(income: 0.0, expense: balanceAmount.abs());
    }
  }

  // Load user balances from backend (stubbed for now)
  Future<void> _loadUserBalances() async {
    try {
      // TODO: Implement actual balance loading from Supabase
      // For now, generate mock balances for existing groups
      _balances.clear();
      
      final currentUserId = _authService.currentUser?.id;
      if (currentUserId != null) {
        for (final group in _groups) {
          _balances.add(UserBalance(
            userId: currentUserId,
            groupId: group.id,
            balance: 0.0, // TODO: Calculate actual balance
            oweBreakdown: {},
          ));
        }
      }
    } catch (e) {
      debugPrint('Error loading user balances: $e');
    }
  }

  Future<void> createGroup({
    required String name,
    required String description,
    required Color color,
  }) async {
    // Placeholder - implement when models are fixed
    throw UnsupportedError('Group creation temporarily disabled during migration');
  }

  Future<void> addMemberToGroup(String groupId, String email, {String? name}) async {
    throw UnsupportedError('Add member temporarily disabled during migration');
  }

  Future<void> removeMemberFromGroup(String groupId, String memberUserId) async {
    throw UnsupportedError('Remove member temporarily disabled during migration');
  }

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
    throw UnsupportedError('Add expense temporarily disabled during migration');
  }

  Future<void> settleExpense(String groupId, String expenseId) async {
    throw UnsupportedError('Settle expense temporarily disabled during migration');
  }

  Future<void> loadUserGroups() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      if (_authService.isAuthenticated) {
        // TODO: Load from Supabase when configured
        // final groupsData = await _supabaseService.getUserGroups();
        // _groups = groupsData.map((data) => _mapToExpenseGroup(data)).toList();
        
        // For now, use empty list to prevent crashes
        _groups = [];
      }
      
      await _loadUserBalances();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error loading user groups: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadGroupExpenses(String groupId) async {
    try {
      if (_authService.isAuthenticated) {
        // TODO: Load from Supabase when configured
        // final expensesData = await _supabaseService.getGroupExpenses(groupId);
        // _selectedGroupExpenses = expensesData.map((data) => _mapToGroupExpense(data)).toList();
        
        // For now, use empty list
        _selectedGroupExpenses = [];
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error loading group expenses: $e');
    }
  }

  Future<void> loadUserNotifications() async {
    try {
      if (_authService.isAuthenticated) {
        // TODO: Load from Supabase when configured
        // final notificationsData = await _supabaseService.getNotifications();
        // _notifications = notificationsData.map((data) => _mapToGroupNotification(data)).toList();
        
        // For now, use empty list
        _notifications = [];
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error loading notifications: $e');
    }
  }

  void selectGroup(String groupId) {
    try {
      if (_groups.isEmpty) {
        _selectedGroup = null;
        notifyListeners();
        return;
      }
      
      final foundGroup = _groups.where((group) => group.id == groupId).firstOrNull;
      _selectedGroup = foundGroup ?? _groups.first;
      
      // Load expenses for the selected group
      if (_selectedGroup != null) {
        loadGroupExpenses(_selectedGroup!.id);
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error selecting group: $e');
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    // Placeholder
  }

  double getUserBalance(String groupId) {
    return 0.0;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
