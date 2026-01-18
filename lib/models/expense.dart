import 'category.dart';

class Expense {
  final int? id;
  final double amount;
  final int categoryId;
  final String? note;
  final DateTime date;
  final Category? category;

  Expense({
    this.id,
    required this.amount,
    required this.categoryId,
    this.note,
    required this.date,
    this.category,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as int?,
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['category_id'] as int,
      note: json['note'] as String?,
      date: DateTime.parse(json['date'] as String),
      category: json['categories'] != null 
          ? Category.fromJson(json['categories'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'category_id': categoryId,
      'note': note,
      'date': date.toIso8601String(),
    };
  }
}