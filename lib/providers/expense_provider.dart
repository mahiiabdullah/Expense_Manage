import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/group.dart';
import '../models/balance.dart';
import '../services/storage_service.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  List<Group> _groups = [];
  Balance _totalBalance = Balance.zero();
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  List<Group> get groups => _groups;
  Balance get totalBalance => _totalBalance;
  bool get isLoading => _isLoading;

  List<Transaction> get recentTransactions {
    final sorted = List<Transaction>.from(_transactions);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(5).toList();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await StorageService.getTransactions();
      _groups = await StorageService.getGroups();
      _totalBalance = await StorageService.calculateTotalBalance();
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    await StorageService.saveTransaction(transaction);
    await loadData();
  }

  Future<void> updateTransaction(String id, Transaction transaction) async {
    await StorageService.updateTransaction(id, transaction);
    await loadData();
  }

  Future<void> deleteTransaction(String id) async {
    await StorageService.deleteTransaction(id);
    await loadData();
  }

  Future<void> addGroup(Group group) async {
    await StorageService.saveGroup(group);
    await loadData();
  }

  Future<void> updateGroup(String id, Group group) async {
    await StorageService.updateGroup(id, group);
    await loadData();
  }

  Future<void> deleteGroup(String id) async {
    await StorageService.deleteGroup(id);
    await loadData();
  }

  Future<Balance> getGroupBalance(String groupId) async {
    return await StorageService.calculateGroupBalance(groupId);
  }

  String getGroupName(String groupId) {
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
  }

  Group? getGroup(String groupId) {
    try {
      return _groups.firstWhere((g) => g.id == groupId);
    } catch (e) {
      return null;
    }
  }
}
