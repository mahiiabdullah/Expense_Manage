import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'lib/services/storage_repository.dart';
import 'lib/models/transaction.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('=== Adding Sample Data ===');
  print('Platform: ${kIsWeb ? "Web" : "Mobile"}');
  
  try {
    // Get groups first
    final groups = await StorageRepository.getGroups();
    print('Available groups: ${groups.map((g) => g.name).join(", ")}');
    
    if (groups.isEmpty) {
      print('❌ No groups found! Cannot add transactions without groups.');
      return;
    }
    
    // Add some sample transactions
    final sampleTransactions = [
      Transaction(
        id: 'sample-1',
        amount: 50.00,
        note: 'Grocery Shopping',
        type: TransactionType.expense,
        category: 'Food & Drinks',
        groupId: groups.first.id,
        date: DateTime.now().subtract(Duration(days: 1)),
        createdAt: DateTime.now(),
      ),
      Transaction(
        id: 'sample-2',
        amount: 1200.00,
        note: 'Salary Payment',
        type: TransactionType.income,
        category: 'Salary',
        groupId: groups.first.id,
        date: DateTime.now().subtract(Duration(days: 2)),
        createdAt: DateTime.now(),
      ),
      Transaction(
        id: 'sample-3',
        amount: 25.50,
        note: 'Coffee with friends',
        type: TransactionType.expense,
        category: 'Food & Drinks',
        groupId: groups.length > 1 ? groups[1].id : groups.first.id,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      ),
    ];
    
    print('\nAdding ${sampleTransactions.length} sample transactions...');
    
    for (var transaction in sampleTransactions) {
      await StorageRepository.saveTransaction(transaction);
      print('✅ Added: ${transaction.note} - \$${transaction.amount} (${transaction.type.name})');
    }
    
    // Verify by loading all transactions
    final allTransactions = await StorageRepository.getTransactions();
    print('\n=== Final Results ===');
    print('Total transactions in storage: ${allTransactions.length}');
    
    if (allTransactions.isNotEmpty) {
      print('\nAll transactions:');
      for (var transaction in allTransactions) {
        print('- ${transaction.note}: \$${transaction.amount} (${transaction.type.name}) [${transaction.date.toString().split(' ')[0]}]');
      }
    }
    
    print('\n✅ Sample data added successfully!');
    print('🎉 You should now see transactions in the app!');
    
  } catch (e) {
    print('❌ Error adding sample data: $e');
  }
}
