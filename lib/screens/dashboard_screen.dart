import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_layout.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/custom_cards.dart';
import '../widgets/empty_states.dart';
import '../providers/expense_provider.dart';
import '../services/auth_service.dart';
import '../services/theme_service.dart';
import '../models/transaction.dart';
import '../models/balance.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../utils/error_handler.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with ErrorHandlerMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDashboardData();
    });
  }

  Future<void> _loadDashboardData() async {
    try {
      final provider = context.read<ExpenseProvider>();
      await provider.loadData();
      
      if (mounted && provider.lastError != null) {
        handleError(
          provider.lastError!,
          showSnackBar: true,
          showDialog: false,
        );
      }
    } catch (e) {
      if (mounted) {
        handleError(
          e,
          customMessage: 'Failed to load dashboard data',
          errorType: ErrorType.database,
          showSnackBar: true,
          showDialog: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return AppLayout(
            title: 'Dashboard',
            currentPath: '/',
            child: const LoadingWidget(message: 'Loading your finances...'),
          );
        }

        return AppLayout(
          title: 'Dashboard',
          currentPath: '/',
          actions: [
            Consumer<ThemeService>(
              builder: (context, themeService, child) {
                return IconButton(
                  icon: Icon(themeService.themeModeIcon),
                  onPressed: () => themeService.toggleTheme(),
                  tooltip: 'Theme: ${themeService.themeModeDisplayName}',
                );
              },
            ),
            Consumer<AuthService>(
              builder: (context, authService, child) {
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.account_circle),
                  onSelected: (value) {
                    if (value == 'logout') {
                      _handleLogout(context);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      enabled: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            authService.displayName,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (authService.userEmail != null)
                            Text(
                              authService.userEmail!,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                              ),
                            ),
                          if (authService.isDemoMode)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Demo Mode',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).primaryColor,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem<String>(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout),
                          SizedBox(width: 8),
                          Text('Logout'),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
          child: RefreshIndicator(
            onRefresh: () async {
              try {
                await provider.loadData();
                if (mounted && provider.lastError != null) {
                  handleError(
                    provider.lastError!,
                    showSnackBar: true,
                    showDialog: false,
                  );
                } else if (mounted) {
                  showSuccess('Data refreshed successfully');
                }
              } catch (e) {
                if (mounted) {
                  handleError(
                    e,
                    customMessage: 'Failed to refresh data',
                    errorType: ErrorType.database,
                    showSnackBar: true,
                    showDialog: false,
                  );
                }
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Header
                  SlideInAnimation(
                    delay: 0,
                    child: _buildWelcomeHeader(),
                  ),
                  const SizedBox(height: 24),
                  
                  // Summary Cards
                  SlideInAnimation(
                    delay: 100,
                    child: _buildSummaryCards(provider.totalBalance),
                  ),
                  const SizedBox(height: 24),
                  
                  // Groups Overview
                  SlideInAnimation(
                    delay: 200,
                    child: _buildGroupsOverview(provider),
                  ),
                  const SizedBox(height: 24),
                  
                  // Recent Transactions
                  SlideInAnimation(
                    delay: 300,
                    child: _buildRecentTransactions(provider),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeHeader() {
    final hour = DateTime.now().hour;
    String greeting;
    IconData greetingIcon;
    
    if (hour < 12) {
      greeting = 'Good Morning';
      greetingIcon = LucideIcons.sunrise;
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      greetingIcon = LucideIcons.sun;
    } else {
      greeting = 'Good Evening';
      greetingIcon = LucideIcons.moon;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              greetingIcon,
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
                  greeting,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Text(
                  'Welcome back to your finances',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(Balance balance) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildGradientSummaryCard(
                'Total Income',
                balance.income,
                AppTheme.incomeGradient,
                LucideIcons.trendingUp,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGradientSummaryCard(
                'Total Expenses',
                balance.expense,
                AppTheme.expenseGradient,
                LucideIcons.trendingDown,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildGradientSummaryCard(
          'Net Balance',
          balance.balance,
          balance.balance >= 0 ? AppTheme.incomeGradient : AppTheme.expenseGradient,
          LucideIcons.wallet,
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildGradientSummaryCard(
    String title,
    double amount,
    Gradient gradient,
    IconData icon, {
    bool isFullWidth = false,
  }) {
    return GradientCard(
      gradient: gradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedCounter(
            value: amount,
            prefix: '\$',
            style: TextStyle(
              color: Colors.white,
              fontSize: isFullWidth ? 28 : 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsOverview(ExpenseProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Groups Overview',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => context.go('/groups'),
                  child: const Text('Manage'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (provider.groups.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No groups yet'),
                ),
              )
            else
              Column(
                children: provider.groups.map((group) {
                  return FutureBuilder<Balance>(
                    future: provider.getGroupBalance(group.id),
                    builder: (context, snapshot) {
                      final balance = snapshot.data ?? Balance.zero();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: group.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    group.name,
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${AppUtils.formatCurrency(balance.income)} in • ${AppUtils.formatCurrency(balance.expense)} out',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AppUtils.formatCurrency(balance.balance),
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: balance.balance >= 0
                                    ? AppTheme.incomeColor
                                    : AppTheme.expenseColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactions(ExpenseProvider provider) {
    final recentTransactions = provider.recentTransactions;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.clock, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Recent Transactions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => context.go('/transactions'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (recentTransactions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const Text('No transactions yet'),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => context.go('/add'),
                        child: const Text('Add your first transaction'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: recentTransactions.map((transaction) {
                  return _buildTransactionItem(transaction, provider);
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction, ExpenseProvider provider) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        transaction.type.name,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      provider.getGroupName(transaction.groupId),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.note ?? transaction.category ?? 'Transaction',
                  style: Theme.of(context).textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                Text(
                  AppUtils.formatDate(transaction.date),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'}${AppUtils.formatCurrency(transaction.amount)}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context) async {
    try {
      final shouldLogout = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Logout'),
            ),
          ],
        ),
      );

      if (shouldLogout == true && mounted) {
        final authService = Provider.of<AuthService>(context, listen: false);
        await authService.logout();
        
        if (mounted) {
          if (authService.lastError != null) {
            handleError(
              authService.lastError!,
              showSnackBar: true,
              showDialog: false,
            );
          } else {
            showSuccess('Logged out successfully');
          }
          context.go('/login');
        }
      }
    } catch (e) {
      if (mounted) {
        handleError(
          e,
          customMessage: 'An error occurred during logout',
          errorType: ErrorType.general,
          showSnackBar: true,
          showDialog: false,
        );
      }
    }
  }
}
