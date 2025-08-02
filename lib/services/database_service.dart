import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/transaction.dart' as models;
import '../models/group.dart';
import '../models/balance.dart';

class DatabaseService {
  static Database? _database;
  static const String _dbName = 'expense_tracker.db';
  static const int _version = 1;

  // Table names
  static const String _transactionsTable = 'transactions';
  static const String _groupsTable = 'groups';

  static Future<Database> get database async {
    // Check if running on web
    if (kIsWeb) {
      throw UnsupportedError('SQLite is not supported on web. Use SharedPreferences instead.');
    }
    
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _version,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _createTables(Database db, int version) async {
    // Create groups table
    await db.execute('''
      CREATE TABLE $_groupsTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE $_transactionsTable (
        id TEXT PRIMARY KEY,
        group_id TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        date INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (group_id) REFERENCES $_groupsTable (id)
      )
    ''');

    // Insert default groups
    await _insertDefaultGroups(db);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here if needed
  }

  static Future<void> _insertDefaultGroups(Database db) async {
    final defaultGroups = [
      {
        'id': 'personal',
        'name': 'Personal',
        'color': 0xFF059669,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': 'foundation-x',
        'name': 'Foundation X',
        'color': 0xFF3b82f6,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': 'foundation-y',
        'name': 'Foundation Y',
        'color': 0xFF8b5cf6,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
    ];

    for (final group in defaultGroups) {
      await db.insert(_groupsTable, group);
    }
  }

  // Transaction methods
  static Future<List<models.Transaction>> getTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      _transactionsTable,
      orderBy: 'created_at DESC',
    );

    return results.map((map) => models.Transaction.fromMap(map)).toList();
  }

  static Future<void> saveTransaction(models.Transaction transaction) async {
    final db = await database;
    await db.insert(
      _transactionsTable,
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateTransaction(models.Transaction transaction) async {
    final db = await database;
    await db.update(
      _transactionsTable,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  static Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete(
      _transactionsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Group methods
  static Future<List<Group>> getGroups() async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      _groupsTable,
      orderBy: 'created_at ASC',
    );

    return results.map((map) => Group.fromMap(map)).toList();
  }

  static Future<void> saveGroup(Group group) async {
    try {
      final db = await database;
      await db.insert(
        _groupsTable,
        group.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> updateGroup(Group group) async {
    final db = await database;
    await db.update(
      _groupsTable,
      group.toMap(),
      where: 'id = ?',
      whereArgs: [group.id],
    );
  }

  static Future<void> deleteGroup(String id) async {
    final db = await database;
    
    // First delete all transactions in this group
    await db.delete(
      _transactionsTable,
      where: 'group_id = ?',
      whereArgs: [id],
    );
    
    // Then delete the group
    await db.delete(
      _groupsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> clearAllData() async {
    final db = await database;
    await db.delete(_transactionsTable);
    await db.delete(_groupsTable);
    await _insertDefaultGroups(db);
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
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      _transactionsTable,
      where: 'group_id = ?',
      whereArgs: [groupId],
    );

    final transactions = results.map((map) => models.Transaction.fromMap(map)).toList();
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
}
