import 'dart:convert';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../models/group.dart';
import '../models/balance.dart';

class StorageService {
  static const String _transactionsKey = 'money-tracker-transactions';
  static const String _groupsKey = 'money-tracker-groups';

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

  // Transactions
  static Future<List<Transaction>> getTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? transactionsJson = prefs.getString(_transactionsKey);
      
      if (transactionsJson == null) return [];
      
      final List<dynamic> transactionsList = json.decode(transactionsJson);
      return transactionsList
          .map((json) => Transaction.fromJson(json))
          .toList();
    } catch (e) {
      print('Error loading transactions: $e');
      return [];
    }
  }

  static Future<void> saveTransaction(Transaction transaction) async {
    try {
      final transactions = await getTransactions();
      transactions.add(transaction);
      await _saveTransactions(transactions);
    } catch (e) {
      print('Error saving transaction: $e');
    }
  }

  static Future<void> updateTransaction(String id, Transaction transaction) async {
    try {
      final transactions = await getTransactions();
      final index = transactions.indexWhere((t) => t.id == id);
      if (index != -1) {
        transactions[index] = transaction;
        await _saveTransactions(transactions);
      }
    } catch (e) {
      print('Error updating transaction: $e');
    }
  }

  static Future<void> deleteTransaction(String id) async {
    try {
      final transactions = await getTransactions();
      transactions.removeWhere((t) => t.id == id);
      await _saveTransactions(transactions);
    } catch (e) {
      print('Error deleting transaction: $e');
    }
  }

  static Future<void> _saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = json.encode(
      transactions.map((t) => t.toJson()).toList(),
    );
    await prefs.setString(_transactionsKey, transactionsJson);
  }

  // Groups
  static Future<List<Group>> getGroups() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? groupsJson = prefs.getString(_groupsKey);
      
      if (groupsJson == null) {
        // Initialize with default groups
        await _saveGroups(_defaultGroups);
        return _defaultGroups;
      }
      
      final List<dynamic> groupsList = json.decode(groupsJson);
      return groupsList.map((json) => Group.fromJson(json)).toList();
    } catch (e) {
      print('Error loading groups: $e');
      return _defaultGroups;
    }
  }

  static Future<void> saveGroup(Group group) async {
    try {
      final groups = await getGroups();
      groups.add(group);
      await _saveGroups(groups);
    } catch (e) {
      print('Error saving group: $e');
    }
  }

  static Future<void> updateGroup(String id, Group group) async {
    try {
      final groups = await getGroups();
      final index = groups.indexWhere((g) => g.id == id);
      if (index != -1) {
        groups[index] = group;
        await _saveGroups(groups);
      }
    } catch (e) {
      print('Error updating group: $e');
    }
  }

  static Future<void> deleteGroup(String id) async {
    try {
      final groups = await getGroups();
      groups.removeWhere((g) => g.id == id);
      await _saveGroups(groups);
    } catch (e) {
      print('Error deleting group: $e');
    }
  }

  static Future<void> _saveGroups(List<Group> groups) async {
    final prefs = await SharedPreferences.getInstance();
    final groupsJson = json.encode(groups.map((g) => g.toJson()).toList());
    await prefs.setString(_groupsKey, groupsJson);
  }

  // Balance calculations
  static Future<Balance> calculateTotalBalance() async {
    final transactions = await getTransactions();
    double income = 0;
    double expense = 0;

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
      }
    }

    return Balance(income: income, expense: expense);
  }

  static Future<Balance> calculateGroupBalance(String groupId) async {
    final transactions = await getTransactions();
    double income = 0;
    double expense = 0;

    for (final transaction in transactions.where((t) => t.groupId == groupId)) {
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
      }
    }

    return Balance(income: income, expense: expense);
  }
}
