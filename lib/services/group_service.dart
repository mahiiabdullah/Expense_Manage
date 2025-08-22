import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/expense_group.dart';
import 'notification_service.dart';

class GroupService {
  static final GroupService _instance = GroupService._internal();
  factory GroupService() => _instance;
  GroupService._internal();

  final Map<String, ExpenseGroup> _groups = {};
  final Map<String, List<GroupExpense>> _groupExpenses = {};
  final Map<String, List<GroupNotification>> _groupNotifications = {};
  final Map<String, List<UserBalance>> _userBalances = {};
  
  final _uuid = const Uuid();
  final _groupsController = StreamController<List<ExpenseGroup>>.broadcast();
  final _expensesController = StreamController<List<GroupExpense>>.broadcast();
  final _notificationsController = StreamController<List<GroupNotification>>.broadcast();
  final _balancesController = StreamController<List<UserBalance>>.broadcast();

  // Streams for real-time updates
  Stream<List<ExpenseGroup>> get groupsStream => _groupsController.stream;
  Stream<List<GroupExpense>> get expensesStream => _expensesController.stream;
  Stream<List<GroupNotification>> get notificationsStream => _notificationsController.stream;
  Stream<List<UserBalance>> get balancesStream => _balancesController.stream;

  // Group Management
  Future<ExpenseGroup> createGroup({
    required String name,
    required String description,
    required String adminId,
    String color = '#2196F3',
  }) async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay

    final group = ExpenseGroup(
      id: _uuid.v4(),
      name: name,
      description: description,
      color: color,
      adminId: adminId,
      members: [
        GroupMember(
          userId: adminId,
          email: 'admin@example.com', // In real app, get from user service
          name: 'Admin User',
          role: GroupRole.admin,
          joinedAt: DateTime.now(),
        ),
      ],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      settings: GroupSettings(),
    );

    _groups[group.id] = group;
    _groupExpenses[group.id] = [];
    _groupNotifications[group.id] = [];
    _userBalances[group.id] = [];

    _groupsController.add(_groups.values.toList());
    
    return group;
  }

  Future<void> addMemberToGroup({
    required String groupId,
    required String email,
    required String name,
    required String adminId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final group = _groups[groupId];
    if (group == null || group.adminId != adminId) {
      throw Exception('Only group admin can add members');
    }

    // Check if member already exists
    if (group.members.any((m) => m.email == email)) {
      throw Exception('Member already exists in group');
    }

    final newMember = GroupMember(
      userId: _uuid.v4(),
      email: email,
      name: name,
      role: GroupRole.member,
      joinedAt: DateTime.now(),
    );

    final updatedMembers = [...group.members, newMember];
    final updatedGroup = group.copyWith(members: updatedMembers);
    
    _groups[groupId] = updatedGroup;

    // Send notification to all members
    await _sendNotificationToGroup(
      groupId: groupId,
      type: NotificationType.memberAdded,
      title: 'New Member Added',
      message: '$name joined the group',
      excludeUserId: adminId,
    );

    _groupsController.add(_groups.values.toList());
  }

  Future<void> removeMemberFromGroup({
    required String groupId,
    required String memberUserId,
    required String adminId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final group = _groups[groupId];
    if (group == null || group.adminId != adminId) {
      throw Exception('Only group admin can remove members');
    }

    final memberToRemove = group.members.firstWhere(
      (m) => m.userId == memberUserId,
      orElse: () => throw Exception('Member not found'),
    );

    final updatedMembers = group.members.where((m) => m.userId != memberUserId).toList();
    final updatedGroup = group.copyWith(members: updatedMembers);
    
    _groups[groupId] = updatedGroup;

    // Send notification to remaining members
    await _sendNotificationToGroup(
      groupId: groupId,
      type: NotificationType.memberRemoved,
      title: 'Member Removed',
      message: '${memberToRemove.name} left the group',
      excludeUserId: adminId,
    );

    _groupsController.add(_groups.values.toList());
  }

  // Expense Management
  Future<GroupExpense> addExpense({
    required String groupId,
    required String addedBy,
    required String title,
    String? description,
    required double amount,
    required String category,
    required ExpenseType type,
    List<String>? specificUserIds,
    DateTime? date,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final group = _groups[groupId];
    if (group == null) {
      throw Exception('Group not found');
    }

    // Check if user is allowed to add expenses
    final member = group.members.firstWhere(
      (m) => m.userId == addedBy,
      orElse: () => throw Exception('User not a member of this group'),
    );

    if (!group.settings.allowMemberAddExpenses && member.role != GroupRole.admin) {
      throw Exception('Only admins can add expenses in this group');
    }

    // Calculate splits based on expense type
    List<ExpenseSplit> splits = [];
    
    switch (type) {
      case ExpenseType.shared:
        // Split equally among all active members
        final activeMembers = group.members.where((m) => m.isActive).toList();
        final splitAmount = amount / activeMembers.length;
        splits = activeMembers.map((m) => ExpenseSplit(
          userId: m.userId,
          amount: splitAmount,
        )).toList();
        break;
        
      case ExpenseType.specific:
        // Split among specified users
        if (specificUserIds == null || specificUserIds.isEmpty) {
          throw Exception('Specific user IDs required for specific expense type');
        }
        final splitAmount = amount / specificUserIds.length;
        splits = specificUserIds.map((userId) => ExpenseSplit(
          userId: userId,
          amount: splitAmount,
        )).toList();
        break;
        
      case ExpenseType.personal:
        // Only the person who added it pays
        splits = [ExpenseSplit(
          userId: addedBy,
          amount: amount,
          paidAmount: amount,
          isPaid: true,
        )];
        break;
    }

    final expense = GroupExpense(
      id: _uuid.v4(),
      groupId: groupId,
      addedBy: addedBy,
      title: title,
      description: description,
      amount: amount,
      category: category,
      type: type,
      date: date ?? DateTime.now(),
      splits: splits,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _groupExpenses[groupId]!.add(expense);

    // Update balances
    await _updateUserBalances(groupId);

    // Send notifications
    if (type != ExpenseType.personal) {
      await _sendNotificationToGroup(
        groupId: groupId,
        type: NotificationType.expenseAdded,
        title: 'New Expense Added',
        message: '${member.name} added "${title}" - \$${amount.toStringAsFixed(2)}',
        excludeUserId: addedBy,
        data: {'expenseId': expense.id},
      );
    }

    _expensesController.add(_groupExpenses[groupId]!);
    
    return expense;
  }

  Future<void> settleExpense({
    required String groupId,
    required String expenseId,
    required String userId,
    required double amount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final expenses = _groupExpenses[groupId];
    if (expenses == null) return;

    final expenseIndex = expenses.indexWhere((e) => e.id == expenseId);
    if (expenseIndex == -1) throw Exception('Expense not found');

    final expense = expenses[expenseIndex];
    final splitIndex = expense.splits.indexWhere((s) => s.userId == userId);
    if (splitIndex == -1) throw Exception('User not part of this expense');

    final updatedSplit = expense.splits[splitIndex].copyWith(
      paidAmount: expense.splits[splitIndex].paidAmount + amount,
      isPaid: expense.splits[splitIndex].paidAmount + amount >= expense.splits[splitIndex].amount,
    );

    final updatedSplits = [...expense.splits];
    updatedSplits[splitIndex] = updatedSplit;

    final updatedExpense = GroupExpense(
      id: expense.id,
      groupId: expense.groupId,
      addedBy: expense.addedBy,
      title: expense.title,
      description: expense.description,
      amount: expense.amount,
      category: expense.category,
      type: expense.type,
      date: expense.date,
      splits: updatedSplits,
      createdAt: expense.createdAt,
      updatedAt: DateTime.now(),
      isSettled: updatedSplits.every((s) => s.isPaid),
    );

    expenses[expenseIndex] = updatedExpense;

    // Update balances
    await _updateUserBalances(groupId);

    // Send notification
    final group = _groups[groupId];
    final user = group?.members.firstWhere((m) => m.userId == userId);
    
    await _sendNotificationToGroup(
      groupId: groupId,
      type: NotificationType.paymentMade,
      title: 'Payment Made',
      message: '${user?.name} paid \$${amount.toStringAsFixed(2)} for "${expense.title}"',
      excludeUserId: userId,
    );

    _expensesController.add(expenses);
  }

  // Balance calculations
  Future<void> _updateUserBalances(String groupId) async {
    final expenses = _groupExpenses[groupId] ?? [];
    final group = _groups[groupId];
    if (group == null) return;

    Map<String, double> userBalances = {};
    Map<String, Map<String, double>> oweBreakdowns = {};

    // Initialize balances
    for (final member in group.members) {
      userBalances[member.userId] = 0.0;
      oweBreakdowns[member.userId] = {};
    }

    // Calculate balances from all expenses
    for (final expense in expenses) {
      final payer = expense.addedBy;
      
      for (final split in expense.splits) {
        if (split.userId != payer) {
          // This user owes the payer
          final owedAmount = split.amount - split.paidAmount;
          if (owedAmount > 0) {
            userBalances[split.userId] = (userBalances[split.userId] ?? 0) - owedAmount;
            userBalances[payer] = (userBalances[payer] ?? 0) + owedAmount;
            
            // Update owe breakdown
            oweBreakdowns[split.userId]![payer] = 
                (oweBreakdowns[split.userId]![payer] ?? 0) + owedAmount;
          }
        }
      }
    }

    // Convert to UserBalance objects
    final balances = userBalances.entries.map((entry) => UserBalance(
      userId: entry.key,
      groupId: groupId,
      balance: entry.value,
      oweBreakdown: oweBreakdowns[entry.key] ?? {},
    )).toList();

    _userBalances[groupId] = balances;
    _balancesController.add(balances);
  }

  // Notification system
  Future<void> _sendNotificationToGroup({
    required String groupId,
    required NotificationType type,
    required String title,
    required String message,
    String? excludeUserId,
    Map<String, dynamic> data = const {},
  }) async {
    final group = _groups[groupId];
    if (group == null || !group.settings.notificationsEnabled) return;

    final notifications = <GroupNotification>[];

    for (final member in group.members) {
      if (member.userId == excludeUserId) continue;

      final notification = GroupNotification(
        id: _uuid.v4(),
        groupId: groupId,
        userId: member.userId,
        type: type,
        title: title,
        message: message,
        data: data,
        createdAt: DateTime.now(),
      );

      notifications.add(notification);
    }

    _groupNotifications[groupId] = [
      ...(_groupNotifications[groupId] ?? []),
      ...notifications,
    ];

    // Send push notifications (integrate with NotificationService)
    for (final notification in notifications) {
      NotificationService().sendNotification(
        title: notification.title,
        body: notification.message,
        data: {
          'type': 'group_notification',
          'groupId': groupId,
          'notificationId': notification.id,
          ...notification.data,
        },
      );
    }

    _notificationsController.add(_groupNotifications[groupId]!);
  }

  // Getters
  List<ExpenseGroup> getUserGroups(String userId) {
    return _groups.values
        .where((group) => group.members.any((m) => m.userId == userId))
        .toList();
  }

  List<GroupExpense> getGroupExpenses(String groupId) {
    return _groupExpenses[groupId] ?? [];
  }

  List<GroupNotification> getUserNotifications(String userId) {
    return _groupNotifications.values
        .expand((notifications) => notifications)
        .where((notification) => notification.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<UserBalance> getGroupBalances(String groupId) {
    return _userBalances[groupId] ?? [];
  }

  UserBalance? getUserBalance(String groupId, String userId) {
    final balances = _userBalances[groupId] ?? [];
    try {
      return balances.firstWhere((balance) => balance.userId == userId);
    } catch (e) {
      return UserBalance(
        userId: userId,
        groupId: groupId,
        balance: 0.0,
        oweBreakdown: {},
      );
    }
  }

  ExpenseGroup? getGroup(String groupId) {
    return _groups[groupId];
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    for (final notifications in _groupNotifications.values) {
      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final notification = notifications[index];
        final updatedNotification = GroupNotification(
          id: notification.id,
          groupId: notification.groupId,
          userId: notification.userId,
          type: notification.type,
          title: notification.title,
          message: notification.message,
          data: notification.data,
          createdAt: notification.createdAt,
          isRead: true,
        );
        notifications[index] = updatedNotification;
        break;
      }
    }
  }

  void dispose() {
    _groupsController.close();
    _expensesController.close();
    _notificationsController.close();
    _balancesController.close();
  }
}
