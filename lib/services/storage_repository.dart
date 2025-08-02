import 'package:flutter/foundation.dart';
import '../models/transaction.dart' as models;
import '../models/group.dart';
import '../models/balance.dart';
import 'database_service.dart';
import 'web_storage_service.dart';

class StorageRepository {
  static Future<List<models.Transaction>> getTransactions() async {
    if (kIsWeb) {
      return await WebStorageService.getTransactions();
    } else {
      return await DatabaseService.getTransactions();
    }
  }

  static Future<void> saveTransaction(models.Transaction transaction) async {
    if (kIsWeb) {
      await WebStorageService.saveTransaction(transaction);
    } else {
      await DatabaseService.saveTransaction(transaction);
    }
  }

  static Future<void> updateTransaction(models.Transaction transaction) async {
    if (kIsWeb) {
      await WebStorageService.updateTransaction(transaction);
    } else {
      await DatabaseService.updateTransaction(transaction);
    }
  }

  static Future<void> deleteTransaction(String id) async {
    if (kIsWeb) {
      await WebStorageService.deleteTransaction(id);
    } else {
      await DatabaseService.deleteTransaction(id);
    }
  }

  static Future<List<Group>> getGroups() async {
    if (kIsWeb) {
      return await WebStorageService.getGroups();
    } else {
      return await DatabaseService.getGroups();
    }
  }

  static Future<void> saveGroup(Group group) async {
    if (kIsWeb) {
      await WebStorageService.saveGroup(group);
    } else {
      await DatabaseService.saveGroup(group);
    }
  }

  static Future<void> updateGroup(Group group) async {
    if (kIsWeb) {
      await WebStorageService.updateGroup(group);
    } else {
      await DatabaseService.updateGroup(group);
    }
  }

  static Future<void> deleteGroup(String id) async {
    if (kIsWeb) {
      await WebStorageService.deleteGroup(id);
    } else {
      await DatabaseService.deleteGroup(id);
    }
  }

  static Future<Balance> calculateTotalBalance() async {
    if (kIsWeb) {
      return await WebStorageService.calculateTotalBalance();
    } else {
      return await DatabaseService.calculateTotalBalance();
    }
  }

  static Future<Balance> calculateGroupBalance(String groupId) async {
    if (kIsWeb) {
      return await WebStorageService.calculateGroupBalance(groupId);
    } else {
      return await DatabaseService.calculateGroupBalance(groupId);
    }
  }

  static Future<void> clearAllData() async {
    if (kIsWeb) {
      await WebStorageService.clearAllData();
    } else {
      await DatabaseService.clearAllData();
    }
  }
}
