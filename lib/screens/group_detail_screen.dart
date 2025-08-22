import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../widgets/app_layout.dart';
import '../widgets/custom_cards.dart';
import '../providers/group_provider.dart';
import '../models/expense_group.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({
    super.key,
    required this.groupId,
  });

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final groupProvider = context.read<GroupProvider>();
      groupProvider.selectGroup(widget.groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GroupProvider>(
      builder: (context, groupProvider, child) {
        final group = groupProvider.selectedGroup;
        
        if (group == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return AppLayout(
          title: group.name,
          currentPath: '/group-detail',
          showBackButton: true,
          child: Column(
            children: [
              _buildGroupHeader(group, groupProvider),
              const SizedBox(height: 16),
              _buildQuickActions(group),
              const SizedBox(height: 16),
              Expanded(
                child: DefaultTabController(
                  length: 3,
                  child: Column(
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Expenses'),
                          Tab(text: 'Balances'),
                          Tab(text: 'Members'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildExpensesTab(groupProvider),
                            _buildBalancesTab(groupProvider),
                            _buildMembersTab(group, groupProvider),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGroupHeader(ExpenseGroup group, GroupProvider groupProvider) {
    final balance = groupProvider.getCurrentUserBalance(group.id);
    
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Color(int.parse(group.color.replaceFirst('#', '0xFF'))),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    LucideIcons.users,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        group.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (balance != null && balance.balance != 0) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (balance.balance > 0 ? AppTheme.incomeColor : AppTheme.expenseColor)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      balance.balance > 0 ? 'You are owed' : 'You owe',
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppUtils.formatCurrency(balance.balance.abs()),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: balance.balance > 0 ? AppTheme.incomeColor : AppTheme.expenseColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(ExpenseGroup group) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              context.push('/group-add-expense/${group.id}');
            },
            icon: const Icon(LucideIcons.plus),
            label: const Text('Add Expense'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showAddMemberDialog(context, group),
            icon: const Icon(LucideIcons.userPlus),
            label: const Text('Add Member'),
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesTab(GroupProvider groupProvider) {
    final expenses = groupProvider.selectedGroupExpenses;
    
    if (expenses.isEmpty) {
      return const Center(
        child: Text('No expenses yet'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildExpenseCard(expense),
        );
      },
    );
  }

  Widget _buildExpenseCard(GroupExpense expense) {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    expense.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getExpenseTypeColor(expense.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    expense.type.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getExpenseTypeColor(expense.type),
                    ),
                  ),
                ),
              ],
            ),
            if (expense.description != null) ...[
              const SizedBox(height: 8),
              Text(
                expense.description!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        AppUtils.formatCurrency(expense.amount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.expenseColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        expense.category,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        AppUtils.formatDate(expense.date),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalancesTab(GroupProvider groupProvider) {
    final balances = groupProvider.selectedGroupBalances;
    
    if (balances.isEmpty) {
      return const Center(
        child: Text('No balances to show'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: balances.length,
      itemBuilder: (context, index) {
        final balance = balances[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildBalanceCard(balance),
        );
      },
    );
  }

  Widget _buildBalanceCard(UserBalance balance) {
    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primaryGradientStart.withOpacity(0.1),
              child: Text(
                balance.userId.substring(0, 2).toUpperCase(),
                style: TextStyle(
                  color: AppTheme.primaryGradientStart,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User ${balance.userId.substring(0, 8)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    balance.balance > 0 ? 'Is owed' : 'Owes',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              AppUtils.formatCurrency(balance.balance.abs()),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: balance.balance > 0 ? AppTheme.incomeColor : AppTheme.expenseColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembersTab(ExpenseGroup group, GroupProvider groupProvider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: group.members.length,
      itemBuilder: (context, index) {
        final member = group.members[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildMemberCard(member, group, groupProvider),
        );
      },
    );
  }

  Widget _buildMemberCard(GroupMember member, ExpenseGroup group, GroupProvider groupProvider) {
    final isAdmin = member.role == GroupRole.admin;
    
    return NeumorphicCard(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isAdmin 
            ? AppTheme.primaryGradientStart.withOpacity(0.1)
            : Colors.grey.withOpacity(0.1),
          child: Text(
            member.name.substring(0, 2).toUpperCase(),
            style: TextStyle(
              color: isAdmin ? AppTheme.primaryGradientStart : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          member.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(member.email),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAdmin)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGradientStart.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Admin',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGradientStart,
                  ),
                ),
              ),
            if (!isAdmin) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(LucideIcons.trash, color: Colors.red),
                onPressed: () => _confirmRemoveMember(context, member, groupProvider),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getExpenseTypeColor(ExpenseType type) {
    switch (type) {
      case ExpenseType.shared:
        return Colors.blue;
      case ExpenseType.specific:
        return Colors.orange;
      case ExpenseType.personal:
        return Colors.green;
    }
  }

  void _showAddMemberDialog(BuildContext context, ExpenseGroup group) {
    showDialog(
      context: context,
      builder: (context) => _AddMemberDialog(group: group),
    );
  }

  void _confirmRemoveMember(BuildContext context, GroupMember member, GroupProvider groupProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Are you sure you want to remove ${member.name} from this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await groupProvider.removeMemberFromGroup(
                groupId: widget.groupId,
                memberUserId: member.userId,
              );
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AddMemberDialog extends StatefulWidget {
  final ExpenseGroup group;

  const _AddMemberDialog({required this.group});

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Member'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Enter member name',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'Enter email address',
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final groupProvider = context.read<GroupProvider>();
              
              await groupProvider.addMemberToGroup(
                groupId: widget.group.id,
                email: _emailController.text.trim(),
                name: _nameController.text.trim(),
              );
              
              if (mounted) {
                Navigator.of(context).pop();
                if (groupProvider.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(groupProvider.errorMessage!),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            }
          },
          child: const Text('Add Member'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}
