import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../widgets/app_layout.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/custom_cards.dart';
import '../providers/expense_provider.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../utils/responsive_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'This Month';
  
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
          title: 'Reports',
          currentPath: '/reports',
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () => provider.loadData(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Period Selection
                        SlideInAnimation(
                          delay: 0,
                          child: _buildPeriodSelector(),
                        ),
                        const SizedBox(height: 24),
                        
                        // Summary Cards
                        SlideInAnimation(
                          delay: 100,
                          child: _buildSummarySection(provider),
                        ),
                        const SizedBox(height: 24),
                        
                        // Expense Breakdown Pie Chart
                        SlideInAnimation(
                          delay: 200,
                          child: _buildExpenseBreakdown(provider),
                        ),
                        const SizedBox(height: 24),
                        
                        // Monthly Trend Line Chart
                        SlideInAnimation(
                          delay: 300,
                          child: _buildMonthlyTrend(provider),
                        ),
                        const SizedBox(height: 24),
                        
                        // Category Analysis Bar Chart
                        SlideInAnimation(
                          delay: 400,
                          child: _buildCategoryAnalysis(provider),
                        ),
                        const SizedBox(height: 24),
                        
                        // Top Categories
                        SlideInAnimation(
                          delay: 500,
                          child: _buildTopCategories(provider),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildPeriodSelector() {
    final periods = ['This Week', 'This Month', 'Last 3 Months', 'This Year'];
    
    return GradientCard(
      gradient: LinearGradient(
        colors: [
          AppTheme.primaryGradientStart.withOpacity(0.1),
          AppTheme.primaryGradientEnd.withOpacity(0.1),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Time Period',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: periods.map((period) {
                final isSelected = period == _selectedPeriod;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(period),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedPeriod = period);
                    },
                    selectedColor: AppTheme.primaryGradientStart.withOpacity(0.2),
                    backgroundColor: Colors.transparent,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(ExpenseProvider provider) {
    final transactions = _getFilteredTransactions(provider.transactions);
    final totalIncome = transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final netBalance = totalIncome - totalExpense;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Total Income',
            totalIncome,
            AppTheme.incomeColor,
            LucideIcons.trendingUp,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            'Total Expense',
            totalExpense,
            AppTheme.expenseColor,
            LucideIcons.trendingDown,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            'Net Balance',
            netBalance,
            netBalance >= 0 ? AppTheme.incomeColor : AppTheme.expenseColor,
            netBalance >= 0 ? LucideIcons.plus : LucideIcons.minus,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color, IconData icon) {
    return NeumorphicCard(
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            AppUtils.formatCurrency(amount.abs()),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseBreakdown(ExpenseProvider provider) {
    final expenses = _getFilteredTransactions(provider.transactions)
        .where((t) => t.type == TransactionType.expense)
        .toList();
    
    if (expenses.isEmpty) {
      return NeumorphicCard(
        child: _buildEmptyChart('No expenses in selected period'),
      );
    }

    final categoryTotals = <String, double>{};
    for (final expense in expenses) {
      final category = expense.category ?? 'Uncategorized';
      categoryTotals[category] = (categoryTotals[category] ?? 0) + expense.amount;
    }

    final colors = [
      AppTheme.expenseColor,
      AppTheme.primaryGradientStart,
      AppTheme.primaryGradientEnd,
      AppTheme.balanceColor,
      Colors.orange,
      Colors.purple,
    ];

    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.pieChart, color: AppTheme.expenseColor),
              const SizedBox(width: 8),
              Text(
                'Expense Breakdown',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: categoryTotals.entries.map((entry) {
                  final index = categoryTotals.keys.toList().indexOf(entry.key);
                  final percentage = (entry.value / categoryTotals.values.fold(0.0, (a, b) => a + b)) * 100;
                  return PieChartSectionData(
                    value: entry.value,
                    title: '${percentage.toStringAsFixed(1)}%',
                    color: colors[index % colors.length],
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
                centerSpaceRadius: 50,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...categoryTotals.entries.map((entry) {
            final index = categoryTotals.keys.toList().indexOf(entry.key);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(entry.key)),
                  Text(
                    AppUtils.formatCurrency(entry.value),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildMonthlyTrend(ExpenseProvider provider) {
    final transactions = provider.transactions;
    final now = DateTime.now();
    final months = <DateTime>[];
    
    // Get last 6 months
    for (int i = 5; i >= 0; i--) {
      months.add(DateTime(now.year, now.month - i, 1));
    }

    final monthlyData = months.map((month) {
      final monthTransactions = transactions.where((t) =>
          t.date.year == month.year && t.date.month == month.month).toList();
      
      final income = monthTransactions
          .where((t) => t.type == TransactionType.income)
          .fold(0.0, (sum, t) => sum + t.amount);
      final expense = monthTransactions
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);

      return {
        'month': month,
        'income': income,
        'expense': expense,
      };
    }).toList();

    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.trendingUp, color: AppTheme.incomeColor),
              const SizedBox(width: 8),
              Text(
                'Monthly Trend (Last 6 Months)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) => Text(
                        AppUtils.formatCurrency(value),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final monthIndex = value.toInt();
                        if (monthIndex >= 0 && monthIndex < months.length) {
                          final month = months[monthIndex];
                          return Text(
                            AppUtils.getMonthName(month.month).substring(0, 3),
                            style: const TextStyle(fontSize: 10),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: true),
                lineBarsData: [
                  // Income line
                  LineChartBarData(
                    spots: monthlyData.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value['income'] as double);
                    }).toList(),
                    isCurved: true,
                    color: AppTheme.incomeColor,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                  ),
                  // Expense line
                  LineChartBarData(
                    spots: monthlyData.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value['expense'] as double);
                    }).toList(),
                    isCurved: true,
                    color: AppTheme.expenseColor,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLegendItem('Income', AppTheme.incomeColor),
              _buildLegendItem('Expense', AppTheme.expenseColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryAnalysis(ExpenseProvider provider) {
    final transactions = _getFilteredTransactions(provider.transactions);
    final categoryTotals = <String, double>{};
    
    for (final transaction in transactions) {
      final category = transaction.category ?? 'Uncategorized';
      categoryTotals[category] = (categoryTotals[category] ?? 0) + transaction.amount;
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCategories = sortedCategories.take(5).toList();

    if (topCategories.isEmpty) {
      return NeumorphicCard(
        child: _buildEmptyChart('No categories in selected period'),
      );
    }

    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.barChart3, color: AppTheme.balanceColor),
              const SizedBox(width: 8),
              Text(
                'Top Categories',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: topCategories.first.value * 1.2,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < topCategories.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              topCategories[index].key.length > 8
                                  ? '${topCategories[index].key.substring(0, 8)}...'
                                  : topCategories[index].key,
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) => Text(
                        AppUtils.formatCurrency(value),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: topCategories.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value.value,
                        color: AppTheme.primaryGradientStart,
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCategories(ExpenseProvider provider) {
    final transactions = _getFilteredTransactions(provider.transactions);
    final categoryTotals = <String, double>{};
    
    for (final transaction in transactions) {
      final category = transaction.category ?? 'Uncategorized';
      categoryTotals[category] = (categoryTotals[category] ?? 0) + transaction.amount;
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedCategories.isEmpty) {
      return const SizedBox.shrink();
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.award, color: AppTheme.balanceColor),
              const SizedBox(width: 8),
              Text(
                'Category Rankings',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...sortedCategories.take(5).map((entry) {
            final index = sortedCategories.indexOf(entry);
            final percentage = (entry.value / sortedCategories.first.value) * 100;
            
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _getRankColor(index),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: percentage / 100,
                          backgroundColor: Colors.grey.withOpacity(0.3),
                          valueColor: AlwaysStoppedAnimation(_getRankColor(index)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        AppUtils.formatCurrency(entry.value),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEmptyChart(String message) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(LucideIcons.barChart3, size: 48, color: Colors.grey),
        const SizedBox(height: 16),
        Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey;
      case 2:
        return Colors.brown;
      default:
        return AppTheme.primaryGradientStart;
    }
  }

  List<Transaction> _getFilteredTransactions(List<Transaction> transactions) {
    final now = DateTime.now();
    
    switch (_selectedPeriod) {
      case 'This Week':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return transactions.where((t) => 
            t.date.isAfter(weekStart.subtract(const Duration(days: 1)))).toList();
      case 'This Month':
        return transactions.where((t) => 
            t.date.year == now.year && t.date.month == now.month).toList();
      case 'Last 3 Months':
        final threeMonthsAgo = DateTime(now.year, now.month - 3, now.day);
        return transactions.where((t) => t.date.isAfter(threeMonthsAgo)).toList();
      case 'This Year':
        return transactions.where((t) => t.date.year == now.year).toList();
      default:
        return transactions;
    }
  }
}
