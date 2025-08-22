enum GroupRole { admin, member }

enum ExpenseType { shared, specific, personal }

enum NotificationType { 
  expenseAdded, 
  expenseUpdated, 
  expenseDeleted,
  memberAdded, 
  memberRemoved,
  paymentMade,
  settingsChanged
}

class ExpenseGroup {
  final String id;
  final String name;
  final String description;
  final String color;
  final String adminId;
  final List<GroupMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;
  final GroupSettings settings;

  ExpenseGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.color,
    required this.adminId,
    required this.members,
    required this.createdAt,
    required this.updatedAt,
    required this.settings,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'color': color,
    'adminId': adminId,
    'members': members.map((m) => m.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'settings': settings.toJson(),
  };

  factory ExpenseGroup.fromJson(Map<String, dynamic> json) => ExpenseGroup(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    color: json['color'],
    adminId: json['adminId'],
    members: (json['members'] as List).map((m) => GroupMember.fromJson(m)).toList(),
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
    settings: GroupSettings.fromJson(json['settings']),
  );

  ExpenseGroup copyWith({
    String? name,
    String? description,
    String? color,
    List<GroupMember>? members,
    GroupSettings? settings,
  }) => ExpenseGroup(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    color: color ?? this.color,
    adminId: adminId,
    members: members ?? this.members,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
    settings: settings ?? this.settings,
  );
}

class GroupMember {
  final String userId;
  final String email;
  final String name;
  final String? avatarUrl;
  final GroupRole role;
  final DateTime joinedAt;
  final bool isActive;

  GroupMember({
    required this.userId,
    required this.email,
    required this.name,
    this.avatarUrl,
    required this.role,
    required this.joinedAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'email': email,
    'name': name,
    'avatarUrl': avatarUrl,
    'role': role.toString(),
    'joinedAt': joinedAt.toIso8601String(),
    'isActive': isActive,
  };

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
    userId: json['userId'],
    email: json['email'],
    name: json['name'],
    avatarUrl: json['avatarUrl'],
    role: GroupRole.values.firstWhere((r) => r.toString() == json['role']),
    joinedAt: DateTime.parse(json['joinedAt']),
    isActive: json['isActive'] ?? true,
  );
}

class GroupSettings {
  final bool autoSplit;
  final bool allowMemberAddExpenses;
  final bool requireApprovalForExpenses;
  final String defaultCurrency;
  final bool notificationsEnabled;

  GroupSettings({
    this.autoSplit = true,
    this.allowMemberAddExpenses = true,
    this.requireApprovalForExpenses = false,
    this.defaultCurrency = 'USD',
    this.notificationsEnabled = true,
  });

  Map<String, dynamic> toJson() => {
    'autoSplit': autoSplit,
    'allowMemberAddExpenses': allowMemberAddExpenses,
    'requireApprovalForExpenses': requireApprovalForExpenses,
    'defaultCurrency': defaultCurrency,
    'notificationsEnabled': notificationsEnabled,
  };

  factory GroupSettings.fromJson(Map<String, dynamic> json) => GroupSettings(
    autoSplit: json['autoSplit'] ?? true,
    allowMemberAddExpenses: json['allowMemberAddExpenses'] ?? true,
    requireApprovalForExpenses: json['requireApprovalForExpenses'] ?? false,
    defaultCurrency: json['defaultCurrency'] ?? 'USD',
    notificationsEnabled: json['notificationsEnabled'] ?? true,
  );
}

class GroupExpense {
  final String id;
  final String groupId;
  final String addedBy;
  final String title;
  final String? description;
  final double amount;
  final String category;
  final ExpenseType type;
  final DateTime date;
  final List<ExpenseSplit> splits;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSettled;

  GroupExpense({
    required this.id,
    required this.groupId,
    required this.addedBy,
    required this.title,
    this.description,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    required this.splits,
    required this.createdAt,
    required this.updatedAt,
    this.isSettled = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'addedBy': addedBy,
    'title': title,
    'description': description,
    'amount': amount,
    'category': category,
    'type': type.toString(),
    'date': date.toIso8601String(),
    'splits': splits.map((s) => s.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'isSettled': isSettled,
  };

  factory GroupExpense.fromJson(Map<String, dynamic> json) => GroupExpense(
    id: json['id'],
    groupId: json['groupId'],
    addedBy: json['addedBy'],
    title: json['title'],
    description: json['description'],
    amount: json['amount'].toDouble(),
    category: json['category'],
    type: ExpenseType.values.firstWhere((t) => t.toString() == json['type']),
    date: DateTime.parse(json['date']),
    splits: (json['splits'] as List).map((s) => ExpenseSplit.fromJson(s)).toList(),
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
    isSettled: json['isSettled'] ?? false,
  );
}

class ExpenseSplit {
  final String userId;
  final double amount;
  final double paidAmount;
  final bool isPaid;

  ExpenseSplit({
    required this.userId,
    required this.amount,
    this.paidAmount = 0.0,
    this.isPaid = false,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'amount': amount,
    'paidAmount': paidAmount,
    'isPaid': isPaid,
  };

  factory ExpenseSplit.fromJson(Map<String, dynamic> json) => ExpenseSplit(
    userId: json['userId'],
    amount: json['amount'].toDouble(),
    paidAmount: json['paidAmount']?.toDouble() ?? 0.0,
    isPaid: json['isPaid'] ?? false,
  );

  ExpenseSplit copyWith({
    double? amount,
    double? paidAmount,
    bool? isPaid,
  }) => ExpenseSplit(
    userId: userId,
    amount: amount ?? this.amount,
    paidAmount: paidAmount ?? this.paidAmount,
    isPaid: isPaid ?? this.isPaid,
  );
}

class GroupNotification {
  final String id;
  final String groupId;
  final String userId;
  final NotificationType type;
  final String title;
  final String message;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final bool isRead;

  GroupNotification({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data = const {},
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'userId': userId,
    'type': type.toString(),
    'title': title,
    'message': message,
    'data': data,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
  };

  factory GroupNotification.fromJson(Map<String, dynamic> json) => GroupNotification(
    id: json['id'],
    groupId: json['groupId'],
    userId: json['userId'],
    type: NotificationType.values.firstWhere((t) => t.toString() == json['type']),
    title: json['title'],
    message: json['message'],
    data: json['data'] ?? {},
    createdAt: DateTime.parse(json['createdAt']),
    isRead: json['isRead'] ?? false,
  );
}

class UserBalance {
  final String userId;
  final String groupId;
  final double balance; // positive = owed money, negative = owes money
  final Map<String, double> oweBreakdown; // userId -> amount

  UserBalance({
    required this.userId,
    required this.groupId,
    required this.balance,
    required this.oweBreakdown,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'groupId': groupId,
    'balance': balance,
    'oweBreakdown': oweBreakdown,
  };

  factory UserBalance.fromJson(Map<String, dynamic> json) => UserBalance(
    userId: json['userId'],
    groupId: json['groupId'],
    balance: json['balance'].toDouble(),
    oweBreakdown: Map<String, double>.from(json['oweBreakdown']),
  );
}
