import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/group.dart';
import '../models/balance.dart';
import '../models/expense_group.dart';
import '../services/supabase_service.dart';
import '../utils/error_handler.dart';

class ExpenseProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  
  List<Transaction> _transactions = [];
  List<Group> _groups = [];
  Balance _totalBalance = Balance.zero();
  bool _isLoading = false;
  AppError? _lastError;
  final Map<String, bool> _operationStates = {};

  List<Transaction> get transactions => _transactions;
  List<Group> get groups => _groups;
  Balance get totalBalance => _totalBalance;
  bool get isLoading => _isLoading;
  AppError? get lastError => _lastError;
  
  bool isOperationInProgress(String operation) => _operationStates[operation] ?? false;

  List<Transaction> get recentTransactions {
    try {
      final sorted = List<Transaction>.from(_transactions);
      sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return sorted.take(5).toList();
    } catch (e) {
      _lastError = ErrorHandler.createError(e, message: 'Failed to load recent transactions');
      return [];
    }
  }

  Future<void> loadData() async {
    await _executeWithErrorHandling(
      'loadData',
      () async {
        _isLoading = true;
        _lastError = null;
        notifyListeners();

        // Get user's groups
        final groupsData = await _supabaseService.getUserGroups();
        _groups = groupsData.map((data) => _mapToGroup(data)).toList();
        
        // Get all expenses from all groups
        _transactions.clear();
        for (final group in _groups) {
          final expensesData = await _supabaseService.getGroupExpenses(group.id);
          final groupExpenses = expensesData.map((data) => _mapToTransaction(data, group.id)).toList();
          _transactions.addAll(groupExpenses);
        }
        
        _totalBalance = _calculateTotalBalance(_transactions);
      },
      successMessage: 'Data loaded successfully',
      errorMessage: 'Failed to load expense data',
      errorType: ErrorType.database,
    );
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _executeWithErrorHandling(
      'addTransaction',
      () async {
        await _supabaseService.addExpense(
          groupId: transaction.groupId,
          title: transaction.note ?? 'Expense',
          description: transaction.note,
          amount: transaction.amount,
          category: transaction.category ?? 'Other',
          type: transaction.type == TransactionType.expense ? ExpenseType.shared : ExpenseType.personal,
          splits: [], // Default to empty splits for now
        );
        await loadData();
      },
      successMessage: 'Transaction added successfully',
      errorMessage: 'Failed to add transaction',
      errorType: ErrorType.database,
    );
  }

  Future<void> updateTransaction(String id, Transaction transaction) async {
    await _executeWithErrorHandling(
      'updateTransaction',
      () async {
        // Note: SupabaseService doesn't have updateExpense method yet
        // You'll need to add it to SupabaseService
        throw UnsupportedError('Update transaction not yet implemented');
      },
      successMessage: 'Transaction updated successfully',
      errorMessage: 'Failed to update transaction',
      errorType: ErrorType.database,
    );
  }

  Future<void> deleteTransaction(String id) async {
    await _executeWithErrorHandling(
      'deleteTransaction',
      () async {
        // Note: SupabaseService doesn't have deleteExpense method yet
        // You'll need to add it to SupabaseService
        throw UnsupportedError('Delete transaction not yet implemented');
      },
      successMessage: 'Transaction deleted successfully',
      errorMessage: 'Failed to delete transaction',
      errorType: ErrorType.database,
    );
  }

  Future<void> addGroup(Group group) async {
    await _executeWithErrorHandling(
      'addGroup',
      () async {
        await _supabaseService.createGroup(
          name: group.name,
          description: '',
          color: group.color.value.toRadixString(16),
        );
        await loadData();
      },
      successMessage: 'Group added successfully',
      errorMessage: 'Failed to add group',
      errorType: ErrorType.database,
    );
  }

  Future<void> updateGroup(String id, Group group) async {
    await _executeWithErrorHandling(
      'updateGroup',
      () async {
        // Note: SupabaseService doesn't have updateGroup method yet
        // You'll need to add it to SupabaseService
        throw UnsupportedError('Update group not yet implemented');
      },
      successMessage: 'Group updated successfully',
      errorMessage: 'Failed to update group',
      errorType: ErrorType.database,
    );
  }

  Future<void> deleteGroup(String id) async {
    await _executeWithErrorHandling(
      'deleteGroup',
      () async {
        // Note: SupabaseService doesn't have deleteGroup method yet
        // You'll need to add it to SupabaseService
        throw UnsupportedError('Delete group not yet implemented');
      },
      successMessage: 'Group deleted successfully',
      errorMessage: 'Failed to delete group',
      errorType: ErrorType.database,
    );
  }

  Future<Balance> getGroupBalance(String groupId) async {
    try {
      final groupTransactions = _transactions.where((t) => t.groupId == groupId).toList();
      return _calculateTotalBalance(groupTransactions);
    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: 'Failed to calculate group balance',
        type: ErrorType.database,
      );
      return Balance.zero();
    }
  }

  String getGroupName(String groupId) {
    try {
      final group = _groups.firstWhere(
        (g) => g.id == groupId,
        orElse: () => Group(
          id: 'unknown',
          name: 'Unknown',
          color: const Color(0xFF6B7280),
          createdAt: DateTime.now(),
        ),
      );
      return group.name;
    } catch (e) {
      _lastError = ErrorHandler.createError(e, message: 'Failed to get group name');
      return 'Unknown';
    }
  }

  Group? getGroup(String groupId) {
    try {
      return _groups.firstWhere((g) => g.id == groupId);
    } catch (e) {
      _lastError = ErrorHandler.createError(e, message: 'Group not found');
      return null;
    }
  }

  /// Helper methods for mapping Supabase data to models
  Group _mapToGroup(Map<String, dynamic> data) {
    return Group(
      id: data['id'] ?? '',
      name: data['name'] ?? 'Unnamed Group',
      color: Color(int.parse(data['color'] ?? 'FF6B7280', radix: 16)),
      createdAt: DateTime.parse(data['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Transaction _mapToTransaction(Map<String, dynamic> data, String groupId) {
    return Transaction(
      id: data['id'] ?? '',
      groupId: groupId,
      type: data['amount'] < 0 ? TransactionType.expense : TransactionType.income,
      amount: (data['amount'] ?? 0.0).toDouble().abs(),
      category: data['category'] ?? 'Other',
      note: data['description'] ?? data['title'] ?? 'No description',
      date: DateTime.parse(data['date'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(data['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  /// Calculate total balance from transactions
  Balance _calculateTotalBalance(List<Transaction> transactions) {
    double totalExpenses = 0.0;
    double totalIncome = 0.0;
    
    for (final transaction in transactions) {
      if (transaction.type == TransactionType.expense) {
        totalExpenses += transaction.amount;
      } else {
        totalIncome += transaction.amount;
      }
    }
    
    return Balance(
      income: totalIncome,
      expense: totalExpenses,
    );
  }

  /// Clear last error
  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  /// Refresh data with user feedback
  Future<void> refresh() async {
    await loadData();
  }

  /// Helper method to execute operations with error handling
  Future<T?> _executeWithErrorHandling<T>(
    String operationKey,
    Future<T> Function() operation, {
    String? successMessage,
    String? errorMessage,
    ErrorType errorType = ErrorType.general,
  }) async {
    if (_operationStates[operationKey] == true) {
      return null; // Operation already in progress
    }

    _operationStates[operationKey] = true;
    _lastError = null;
    notifyListeners();

    try {
      final result = await operation();
      return result;
    } catch (e) {
      _lastError = ErrorHandler.createError(
        e,
        message: errorMessage ?? 'Operation failed',
        type: errorType,
      );
      rethrow; // Re-throw to allow UI to handle as needed
    } finally {
      _operationStates[operationKey] = false;
      _isLoading = false;
      notifyListeners();
    }
  }
}
