import 'dart:ui';

class Group {
  final String id;
  final String name;
  final Color color;
  final DateTime createdAt;

  Group({
    required this.id,
    required this.name,
    required this.color,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color.value,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'],
      name: json['name'],
      color: Color(json['color']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Group copyWith({
    String? id,
    String? name,
    Color? color,
    DateTime? createdAt,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
