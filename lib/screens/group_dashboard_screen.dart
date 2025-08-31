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

class GroupDashboardScreen extends StatefulWidget {
  const GroupDashboardScreen({super.key});

  @override
  State<GroupDashboardScreen> createState() => _GroupDashboardScreenState();
}

class _GroupDashboardScreenState extends State<GroupDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GroupProvider>(
      builder: (context, groupProvider, child) {
        return AppLayout(
          title: 'Group Expenses',
          currentPath: '/group-dashboard',
          child: Column(
            children: [
              _buildHeader(groupProvider),
              const SizedBox(height: 16),
              _buildNotificationBadge(groupProvider),
              const SizedBox(height: 16),
              Expanded(
                child: groupProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _buildGroupsList(groupProvider),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(GroupProvider groupProvider) {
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
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    LucideIcons.users,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Group Expenses',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage shared expenses with friends and family',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showCreateGroupDialog(context),
                icon: const Icon(LucideIcons.plus),
                label: const Text('Create New Group'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationBadge(GroupProvider groupProvider) {
    final unreadCount = groupProvider.unreadNotificationsCount;
    
    if (unreadCount == 0) return const SizedBox.shrink();

    return NeumorphicCard(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            LucideIcons.bell,
            color: Colors.orange,
          ),
        ),
        title: Text('$unreadCount unread notifications'),
        subtitle: const Text('Tap to view all notifications'),
        trailing: const Icon(LucideIcons.chevronRight),
        onTap: () => _showNotificationsDialog(context, groupProvider),
      ),
    );
  }

  Widget _buildGroupsList(GroupProvider groupProvider) {
    if (groupProvider.groups.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: groupProvider.groups.length,
      itemBuilder: (context, index) {
        final group = groupProvider.groups[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildGroupCard(group, groupProvider),
        );
      },
    );
  }

  Widget _buildGroupCard(ExpenseGroup group, GroupProvider groupProvider) {
    final balance = groupProvider.getCurrentUserBalanceObject(group.id);
    
    return NeumorphicCard(
      child: InkWell(
        onTap: () {
          groupProvider.selectGroup(group.id);
          context.push('/group-detail/${group.id}');
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Color(int.parse(group.color.replaceFirst('#', '0xFF'))),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      LucideIcons.users,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                group.name,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          group.description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildGroupStat(
                      'Members',
                      group.members.length.toString(),
                      LucideIcons.users,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildGroupStat(
                      'Your Balance',
                      balance != null 
                        ? AppUtils.formatCurrency(balance.balance.abs())
                        : '\$0.00',
                      balance != null && balance.balance > 0 
                        ? LucideIcons.trendingUp 
                        : LucideIcons.trendingDown,
                      balance != null && balance.balance > 0 
                        ? AppTheme.incomeColor 
                        : AppTheme.expenseColor,
                    ),
                  ),
                ],
              ),
              if (balance != null && balance.balance != 0) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (balance.balance > 0 ? AppTheme.incomeColor : AppTheme.expenseColor)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    balance.balance > 0 
                      ? 'You are owed ${AppUtils.formatCurrency(balance.balance)}'
                      : 'You owe ${AppUtils.formatCurrency(balance.balance.abs())}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: balance.balance > 0 ? AppTheme.incomeColor : AppTheme.expenseColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: color.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(60),
              ),
              child: Icon(
                LucideIcons.users,
                size: 60,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Groups Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first group to start sharing expenses with friends and family.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showCreateGroupDialog(context),
              icon: const Icon(LucideIcons.plus),
              label: const Text('Create Your First Group'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _CreateGroupDialog(),
    );
  }

  void _showNotificationsDialog(BuildContext context, GroupProvider groupProvider) {
    showDialog(
      context: context,
      builder: (context) => _NotificationsDialog(groupProvider: groupProvider),
    );
  }
}

class _CreateGroupDialog extends StatefulWidget {
  @override
  State<_CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<_CreateGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedColor = '#2196F3';

  final List<String> _colors = [
    '#2196F3', '#4CAF50', '#FF9800', '#E91E63',
    '#9C27B0', '#00BCD4', '#795548', '#607D8B',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Group'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Group Name',
                hintText: 'e.g., Roommates, Family Trip',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a group name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What is this group for?',
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Choose Color',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _colors.map((color) {
                final isSelected = color == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.black, width: 3)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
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
              
              await groupProvider.createGroup(
                name: _nameController.text.trim(),
                description: _descriptionController.text.trim(),
                color: Color(int.parse(_selectedColor.replaceFirst('#', ''), radix: 16) | 0xFF000000),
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
          child: const Text('Create Group'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

class _NotificationsDialog extends StatelessWidget {
  final GroupProvider groupProvider;

  const _NotificationsDialog({required this.groupProvider});

  @override
  Widget build(BuildContext context) {
    final notifications = groupProvider.notifications;

    return AlertDialog(
      title: const Text('Notifications'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: notifications.isEmpty
            ? const Center(
                child: Text('No notifications'),
              )
            : ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: notification.isRead
                          ? Colors.grey.withOpacity(0.3)
                          : AppTheme.primaryGradientStart.withOpacity(0.2),
                      child: Icon(
                        _getNotificationIcon(notification.type),
                        color: notification.isRead
                            ? Colors.grey
                            : AppTheme.primaryGradientStart,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      notification.title,
                      style: TextStyle(
                        fontWeight: notification.isRead 
                            ? FontWeight.normal 
                            : FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(notification.message),
                    trailing: Text(
                      AppUtils.formatDate(notification.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    onTap: () {
                      if (!notification.isRead) {
                        groupProvider.markNotificationAsRead(notification.id);
                      }
                    },
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.expenseAdded:
        return LucideIcons.plus;
      case NotificationType.memberAdded:
        return LucideIcons.userPlus;
      case NotificationType.memberRemoved:
        return LucideIcons.userMinus;
      case NotificationType.paymentMade:
        return LucideIcons.creditCard;
      default:
        return LucideIcons.bell;
    }
  }
}
