import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../widgets/app_layout.dart';
import '../widgets/search_widgets.dart' as custom;
import '../widgets/empty_states.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/swipe_widgets.dart';
import '../providers/expense_provider.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../utils/category_icons.dart';
import '../utils/responsive_helper.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'All';
  String _sortBy = 'Date (Newest)';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseProvider>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        return AppLayout(
          title: 'Transactions',
          currentPath: '/transactions',
          child: Column(
            children: [
              // Search and Filter Section
              Container(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    custom.SearchBar(
                      onSearchChanged: (query) {
                        setState(() {
                          _searchQuery = query;
                        });
                      },
                      hintText: 'Search transactions...',
                    ),
                    const SizedBox(height: 12),
                    
                    // Filter Row
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                custom.FilterChip(
                                  label: 'All',
                                  isSelected: _selectedFilter == 'All',
                                  onTap: () => setState(() => _selectedFilter = 'All'),
                                ),
                                const SizedBox(width: 8),
                                custom.FilterChip(
                                  label: 'Income',
                                  isSelected: _selectedFilter == 'Income',
                                  icon: LucideIcons.trendingUp,
                                  onTap: () => setState(() => _selectedFilter = 'Income'),
                                ),
                                const SizedBox(width: 8),
                                custom.FilterChip(
                                  label: 'Expense',
                                  isSelected: _selectedFilter == 'Expense',
                                  icon: LucideIcons.trendingDown,
                                  onTap: () => setState(() => _selectedFilter = 'Expense'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Sort Button
                        PopupMenuButton<String>(
                          onSelected: (value) => setState(() => _sortBy = value),
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'Date (Newest)',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.calendarDays),
                                  SizedBox(width: 8),
                                  Text('Date (Newest)'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'Date (Oldest)',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.calendarDays),
                                  SizedBox(width: 8),
                                  Text('Date (Oldest)'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'Amount (High to Low)',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.arrowDown),
                                  SizedBox(width: 8),
                                  Text('Amount (High to Low)'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'Amount (Low to High)',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.arrowUp),
                                  SizedBox(width: 8),
                                  Text('Amount (Low to High)'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'Category',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.tag),
                                  SizedBox(width: 8),
                                  Text('Category'),
                                ],
                              ),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Theme.of(context).primaryColor),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.arrowUpDown, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'Sort',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Transactions List
              Expanded(
                child: provider.isLoading
                    ? LoadingWidget(message: 'Loading transactions...')
                    : RefreshIndicator(
                        onRefresh: () => provider.loadData(),
                        child: _buildTransactionsList(provider),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionsList(ExpenseProvider provider) {
    List<Transaction> transactions = List<Transaction>.from(provider.transactions);
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      transactions = transactions.where((transaction) {
        final searchLower = _searchQuery.toLowerCase();
        return (transaction.note?.toLowerCase().contains(searchLower) ?? false) ||
               (transaction.category?.toLowerCase().contains(searchLower) ?? false) ||
               provider.getGroupName(transaction.groupId).toLowerCase().contains(searchLower) ||
               transaction.amount.toString().contains(searchLower);
      }).toList();
    }
    
    // Apply type filter
    if (_selectedFilter != 'All') {
      final filterType = _selectedFilter == 'Income' 
          ? TransactionType.income 
          : TransactionType.expense;
      transactions = transactions.where((t) => t.type == filterType).toList();
    }
    
    // Apply sorting
    switch (_sortBy) {
      case 'Date (Oldest)':
        transactions.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'Amount (High to Low)':
        transactions.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case 'Amount (Low to High)':
        transactions.sort((a, b) => a.amount.compareTo(b.amount));
        break;
      case 'Category':
        transactions.sort((a, b) {
          final categoryA = a.category ?? 'Uncategorized';
          final categoryB = b.category ?? 'Uncategorized';
          return categoryA.compareTo(categoryB);
        });
        break;
      case 'Date (Newest)':
      default:
        transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    if (transactions.isEmpty) {
      return EmptyStateWidget(
        icon: LucideIcons.receipt,
        title: _searchQuery.isNotEmpty || _selectedFilter != 'All' 
            ? 'No matching transactions'
            : 'No transactions yet',
        subtitle: _searchQuery.isNotEmpty || _selectedFilter != 'All'
            ? 'Try adjusting your search or filters'
            : 'Add your first transaction to get started',
        actionText: _searchQuery.isEmpty && _selectedFilter == 'All' ? 'Add Transaction' : null,
        onAction: _searchQuery.isEmpty && _selectedFilter == 'All' 
            ? () => context.go('/add') 
            : null,
      );
    }

    return ListView.builder(
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        return SlideInAnimation(
          delay: index * 50,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: SwipeToDeleteWrapper(
              onDelete: () => _confirmDelete(transaction, provider),
              confirmMessage: 'Are you sure you want to delete this transaction?',
              child: _buildTransactionItem(transaction, provider),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTransactionItem(Transaction transaction, ExpenseProvider provider) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;
    final group = provider.getGroup(transaction.groupId);
    final categoryIcon = CategoryIcons.getIcon(transaction.category);
    final categoryColor = CategoryIcons.getCategoryColor(transaction.category, isIncome);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showTransactionDetails(transaction, provider),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        categoryColor,
                        categoryColor.withOpacity(0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: categoryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    categoryIcon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.note ?? transaction.category ?? 'Transaction',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (group != null) ...[
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: group.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              group.name,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                          if (transaction.category != null && group != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '•',
                              style: TextStyle(
                                color: Colors.grey.shade400,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (transaction.category != null)
                            Text(
                              transaction.category!,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isIncome ? '+' : '-'}${AppUtils.formatCurrency(transaction.amount)}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppUtils.formatDate(transaction.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTransactionDetails(Transaction transaction, ExpenseProvider provider) {
    final group = provider.getGroup(transaction.groupId);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Transaction Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Type', transaction.type.name.toUpperCase()),
            _buildDetailRow('Amount', AppUtils.formatCurrency(transaction.amount)),
            if (group != null) _buildDetailRow('Group', group.name),
            if (transaction.category != null) 
              _buildDetailRow('Category', transaction.category!),
            if (transaction.note != null) 
              _buildDetailRow('Note', transaction.note!),
            _buildDetailRow('Date', AppUtils.formatFullDate(transaction.date)),
            _buildDetailRow('Created', AppUtils.formatDateTime(transaction.createdAt)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _confirmDelete(transaction, provider);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Transaction transaction, ExpenseProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await provider.deleteTransaction(transaction.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Transaction deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error deleting transaction: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
