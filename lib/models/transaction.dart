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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'type': type.name,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      groupId: json['groupId'],
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
      ),
      amount: json['amount'].toDouble(),
      category: json['category'],
      note: json['note'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['createdAt']),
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
