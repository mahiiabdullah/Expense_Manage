import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/group.dart';
import '../models/balance.dart';
import '../services/storage_repository.dart';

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
      _transactions = await StorageRepository.getTransactions();
      _groups = await StorageRepository.getGroups();
      _totalBalance = await StorageRepository.calculateTotalBalance();
    } catch (e) {
      // Handle error silently in production
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    await StorageRepository.saveTransaction(transaction);
    await loadData();
  }

  Future<void> updateTransaction(String id, Transaction transaction) async {
    await StorageRepository.updateTransaction(transaction);
    await loadData();
  }

  Future<void> deleteTransaction(String id) async {
    await StorageRepository.deleteTransaction(id);
    await loadData();
  }

  Future<void> addGroup(Group group) async {
    try {
      await StorageRepository.saveGroup(group);
      await loadData();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateGroup(String id, Group group) async {
    await StorageRepository.updateGroup(group);
    await loadData();
  }

  Future<void> deleteGroup(String id) async {
    await StorageRepository.deleteGroup(id);
    await loadData();
  }

  Future<Balance> getGroupBalance(String groupId) async {
    return await StorageRepository.calculateGroupBalance(groupId);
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
