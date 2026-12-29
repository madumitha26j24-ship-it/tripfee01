import 'package:material_ui/material_ui.dart';

enum ExpenseCategory {
  transport('Transport', Icons.commute_outlined),
  fuel('Fuel', Icons.local_gas_station_outlined),
  lodging('Lodging', Icons.hotel_outlined),
  meals('Meals', Icons.restaurant_outlined),
  parkingTolls('Parking & Tolls', Icons.local_parking_outlined),
  other('Other', Icons.receipt_long_outlined);

  const ExpenseCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static ExpenseCategory fromName(String? value) {
    return ExpenseCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}

class VisitExpense {
  const VisitExpense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;
  final ExpenseCategory category;
  final double amount;
  final DateTime date;
  final String note;

  VisitExpense copyWith({
    String? id,
    String? title,
    ExpenseCategory? category,
    double? amount,
    DateTime? date,
    String? note,
  }) {
    return VisitExpense(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category.name,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory VisitExpense.fromJson(Map<String, dynamic> json) {
    return VisitExpense(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Expense',
      category: ExpenseCategory.fromName(json['category'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date:
          DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
