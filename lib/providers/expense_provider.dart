import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/group.dart';
import '../models/balance.dart';
import '../services/storage_repository.dart';
import '../utils/error_handler.dart';

class ExpenseProvider extends ChangeNotifier {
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

        final futures = [
          StorageRepository.getTransactions(),
          StorageRepository.getGroups(),
          StorageRepository.calculateTotalBalance(),
        ];

        final results = await Future.wait(futures);
        
        _transactions = results[0] as List<Transaction>;
        _groups = results[1] as List<Group>;
        _totalBalance = results[2] as Balance;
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
        await StorageRepository.saveTransaction(transaction);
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
        await StorageRepository.updateTransaction(transaction);
        await loadData();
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
        await StorageRepository.deleteTransaction(id);
        await loadData();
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
        await StorageRepository.saveGroup(group);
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
        await StorageRepository.updateGroup(group);
        await loadData();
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
        await StorageRepository.deleteGroup(id);
        await loadData();
      },
      successMessage: 'Group deleted successfully',
      errorMessage: 'Failed to delete group',
      errorType: ErrorType.database,
    );
  }

  Future<Balance> getGroupBalance(String groupId) async {
    try {
      return await StorageRepository.calculateGroupBalance(groupId);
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
