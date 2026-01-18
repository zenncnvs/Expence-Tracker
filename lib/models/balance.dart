class Balance {
  final int? id;
  final double initialBalance;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Balance({
    this.id,
    required this.initialBalance,
    required this.createdAt,
    this.updatedAt,
  });

  factory Balance.fromJson(Map<String, dynamic> json) {
    return Balance(
      id: json['id'] as int?,
      initialBalance: (json['initial_balance'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'initial_balance': initialBalance,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}