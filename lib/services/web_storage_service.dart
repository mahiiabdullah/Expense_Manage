import 'dart:convert';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/transaction.dart' as models;
import '../models/group.dart';
import '../models/balance.dart';
import '../utils/error_handler.dart';

class WebStorageService {
  static const String _transactionsKey = 'expense-tracker-transactions';
  static const String _groupsKey = 'expense-tracker-groups';

  static final List<Group> _defaultGroups = [
    Group(
      id: 'personal',
      name: 'Personal',
      color: const Color(0xFF059669),
      createdAt: DateTime.now(),
    ),
    Group(
      id: 'foundation-x',
      name: 'Foundation X',
      color: const Color(0xFF3b82f6),
      createdAt: DateTime.now(),
    ),
    Group(
      id: 'foundation-y',
      name: 'Foundation Y',
      color: const Color(0xFF8b5cf6),
      createdAt: DateTime.now(),
    ),
  ];

  // Transaction methods
  static Future<List<models.Transaction>> getTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? transactionsJson = prefs.getString(_transactionsKey);
      
      if (transactionsJson == null) return [];
      
      final List<dynamic> transactionsList = json.decode(transactionsJson);
      return transactionsList
          .map((map) => models.Transaction.fromMap(map))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading transactions from web storage: $e');
      }
      throw AppError(
        message: 'Failed to load transactions from storage',
        type: ErrorType.storage,
        originalError: e,
      );
    }
  }

  static Future<void> saveTransaction(models.Transaction transaction) async {
    try {
      final transactions = await getTransactions();
      transactions.add(transaction);
      await _saveTransactionsList(transactions);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> updateTransaction(models.Transaction transaction) async {
    try {
      final transactions = await getTransactions();
      final index = transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        transactions[index] = transaction;
        await _saveTransactionsList(transactions);
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> deleteTransaction(String id) async {
    try {
      final transactions = await getTransactions();
      transactions.removeWhere((t) => t.id == id);
      await _saveTransactionsList(transactions);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> _saveTransactionsList(List<models.Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = json.encode(
      transactions.map((t) => t.toMap()).toList(),
    );
    await prefs.setString(_transactionsKey, transactionsJson);
  }

  // Group methods
  static Future<List<Group>> getGroups() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? groupsJson = prefs.getString(_groupsKey);
      
      if (groupsJson == null) {
        // Return default groups and save them
        await _saveGroupsList(_defaultGroups);
        return _defaultGroups;
      }
      
      final List<dynamic> groupsList = json.decode(groupsJson);
      return groupsList.map((map) => Group.fromMap(map)).toList();
    } catch (e) {
      return _defaultGroups;
    }
  }

  static Future<void> saveGroup(Group group) async {
    try {
      final groups = await getGroups();
      groups.add(group);
      await _saveGroupsList(groups);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> updateGroup(Group group) async {
    try {
      final groups = await getGroups();
      final index = groups.indexWhere((g) => g.id == group.id);
      if (index != -1) {
        groups[index] = group;
        await _saveGroupsList(groups);
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> deleteGroup(String id) async {
    try {
      // First delete all transactions in this group
      final transactions = await getTransactions();
      final filteredTransactions = transactions.where((t) => t.groupId != id).toList();
      await _saveTransactionsList(filteredTransactions);
      
      // Then delete the group
      final groups = await getGroups();
      groups.removeWhere((g) => g.id == id);
      await _saveGroupsList(groups);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> _saveGroupsList(List<Group> groups) async {
    final prefs = await SharedPreferences.getInstance();
    final groupsJson = json.encode(groups.map((g) => g.toMap()).toList());
    await prefs.setString(_groupsKey, groupsJson);
  }

  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_transactionsKey);
    await prefs.remove(_groupsKey);
    await _saveGroupsList(_defaultGroups);
  }

  // Balance calculation methods
  static Future<Balance> calculateTotalBalance() async {
    final transactions = await getTransactions();
    double totalIncome = 0.0;
    double totalExpenses = 0.0;

    for (final transaction in transactions) {
      if (transaction.type == models.TransactionType.income) {
        totalIncome += transaction.amount;
      } else {
        totalExpenses += transaction.amount;
      }
    }

    return Balance(
      income: totalIncome,
      expense: totalExpenses,
    );
  }

  static Future<Balance> calculateGroupBalance(String groupId) async {
    final transactions = await getTransactions();
    final groupTransactions = transactions.where((t) => t.groupId == groupId).toList();
    
    double totalIncome = 0.0;
    double totalExpenses = 0.0;

    for (final transaction in groupTransactions) {
      if (transaction.type == models.TransactionType.income) {
        totalIncome += transaction.amount;
      } else {
        totalExpenses += transaction.amount;
      }
    }

    return Balance(
      income: totalIncome,
      expense: totalExpenses,
    );
  }
}
