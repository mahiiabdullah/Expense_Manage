class Transaction {
  final String id;
  final String groupId;
  final TransactionType type;
  final double amount;
  final String? category;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.groupId,
    required this.type,
    required this.amount,
    this.category,
    this.note,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'type': type.name,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      groupId: map['group_id'],
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
      ),
      amount: map['amount'].toDouble(),
      category: map['category'],
      note: map['note'],
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
    );
  }

  Transaction copyWith({
    String? id,
    String? groupId,
    TransactionType? type,
    double? amount,
    String? category,
    String? note,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum TransactionType { income, expense }
