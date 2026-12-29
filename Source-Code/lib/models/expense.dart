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

enum ReimbursementStatus {
  pending('Pending', Icons.hourglass_empty_outlined),
  submitted('Submitted', Icons.upload_file_outlined),
  reimbursed('Reimbursed', Icons.verified_outlined),
  nonReimbursable('Non-reimbursable', Icons.block_outlined);

  const ReimbursementStatus(this.label, this.icon);

  final String label;
  final IconData icon;

  bool get isReimbursable => this != ReimbursementStatus.nonReimbursable;

  ReimbursementStatus get next {
    switch (this) {
      case ReimbursementStatus.pending:
        return ReimbursementStatus.submitted;
      case ReimbursementStatus.submitted:
        return ReimbursementStatus.reimbursed;
      case ReimbursementStatus.reimbursed:
        return ReimbursementStatus.pending;
      case ReimbursementStatus.nonReimbursable:
        return ReimbursementStatus.nonReimbursable;
    }
  }

  static ReimbursementStatus fromName(String? value) {
    return ReimbursementStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => ReimbursementStatus.pending,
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
    this.reimbursementStatus = ReimbursementStatus.pending,
    this.receiptRef = '',
    this.paidBy = 'Self',
  });

  final String id;
  final String title;
  final ExpenseCategory category;
  final double amount;
  final DateTime date;
  final String note;
  final ReimbursementStatus reimbursementStatus;
  final String receiptRef;
  final String paidBy;

  VisitExpense copyWith({
    String? id,
    String? title,
    ExpenseCategory? category,
    double? amount,
    DateTime? date,
    String? note,
    ReimbursementStatus? reimbursementStatus,
    String? receiptRef,
    String? paidBy,
  }) {
    return VisitExpense(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      reimbursementStatus: reimbursementStatus ?? this.reimbursementStatus,
      receiptRef: receiptRef ?? this.receiptRef,
      paidBy: paidBy ?? this.paidBy,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category.name,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
    'reimbursementStatus': reimbursementStatus.name,
    'receiptRef': receiptRef,
    'paidBy': paidBy,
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
      reimbursementStatus: ReimbursementStatus.fromName(
        json['reimbursementStatus'] as String?,
      ),
      receiptRef: json['receiptRef'] as String? ?? '',
      paidBy: (json['paidBy'] as String?)?.isNotEmpty == true
          ? json['paidBy'] as String
          : 'Self',
    );
  }
}
