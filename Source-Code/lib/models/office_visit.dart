import 'package:material_ui/material_ui.dart';

import 'expense.dart';

enum VisitStatus {
  planned('Planned', Icons.schedule_outlined),
  inProgress('In Progress', Icons.timelapse_outlined),
  completed('Completed', Icons.check_circle_outline),
  cancelled('Cancelled', Icons.cancel_outlined);

  const VisitStatus(this.label, this.icon);

  final String label;
  final IconData icon;

  bool get isActive =>
      this == VisitStatus.planned || this == VisitStatus.inProgress;

  static VisitStatus fromName(String? value) {
    return VisitStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => VisitStatus.planned,
    );
  }
}

enum TransportMode {
  car('Car', Icons.directions_car_outlined),
  train('Train', Icons.train_outlined),
  flight('Flight', Icons.flight_outlined),
  cab('Cab / Taxi', Icons.local_taxi_outlined),
  bus('Bus', Icons.directions_bus_outlined),
  other('Other', Icons.alt_route_outlined);

  const TransportMode(this.label, this.icon);

  final String label;
  final IconData icon;

  static TransportMode fromName(String? value) {
    return TransportMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => TransportMode.car,
    );
  }
}

class OfficeVisit {
  const OfficeVisit({
    required this.id,
    required this.officeName,
    required this.city,
    required this.visitDate,
    this.endDate,
    required this.purpose,
    required this.estimatedBudget,
    this.distanceKm = 0,
    this.transportMode = TransportMode.car,
    this.status = VisitStatus.planned,
    this.notes = '',
    this.tags = const [],
    this.expenses = const [],
  });

  final String id;
  final String officeName;
  final String city;
  final DateTime visitDate;
  final DateTime? endDate;
  final String purpose;
  final double estimatedBudget;
  final double distanceKm;
  final TransportMode transportMode;
  final VisitStatus status;
  final String notes;
  final List<String> tags;
  final List<VisitExpense> expenses;

  DateTime get effectiveEndDate => endDate != null && !endDate!.isBefore(visitDate)
      ? endDate!
      : visitDate;

  int get durationDays {
    final start = DateTime(visitDate.year, visitDate.month, visitDate.day);
    final end = DateTime(
      effectiveEndDate.year,
      effectiveEndDate.month,
      effectiveEndDate.day,
    );
    return end.difference(start).inDays + 1;
  }

  bool get isMultiDay => durationDays > 1;

  bool get isUpcoming {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(visitDate.year, visitDate.month, visitDate.day);
    return status.isActive && !start.isBefore(today);
  }

  double get costPerDay => totalActualCost / durationDays;

  double get totalActualCost =>
      expenses.fold<double>(0.0, (sum, item) => sum + item.amount);

  double get remainingBudget => estimatedBudget - totalActualCost;

  bool get isOverBudget => totalActualCost > estimatedBudget;

  double get budgetUsageRatio {
    if (estimatedBudget <= 0) {
      return totalActualCost > 0 ? 1.0 : 0.0;
    }
    return (totalActualCost / estimatedBudget).clamp(0.0, 1.0);
  }

  Map<ExpenseCategory, double> get totalsByCategory {
    final map = <ExpenseCategory, double>{};
    for (final expense in expenses) {
      map[expense.category] = (map[expense.category] ?? 0) + expense.amount;
    }
    return map;
  }

  List<VisitExpense> get reimbursableExpenses =>
      expenses.where((e) => e.reimbursementStatus.isReimbursable).toList();

  double _totalForStatus(ReimbursementStatus status) => expenses
      .where((e) => e.reimbursementStatus == status)
      .fold<double>(0.0, (sum, e) => sum + e.amount);

  double get pendingReimbursementTotal =>
      _totalForStatus(ReimbursementStatus.pending);

  double get submittedReimbursementTotal =>
      _totalForStatus(ReimbursementStatus.submitted);

  double get reimbursedTotal =>
      _totalForStatus(ReimbursementStatus.reimbursed);

  double get nonReimbursableTotal =>
      _totalForStatus(ReimbursementStatus.nonReimbursable);

  OfficeVisit copyWith({
    String? id,
    String? officeName,
    String? city,
    DateTime? visitDate,
    DateTime? endDate,
    bool clearEndDate = false,
    String? purpose,
    double? estimatedBudget,
    double? distanceKm,
    TransportMode? transportMode,
    VisitStatus? status,
    String? notes,
    List<String>? tags,
    List<VisitExpense>? expenses,
  }) {
    return OfficeVisit(
      id: id ?? this.id,
      officeName: officeName ?? this.officeName,
      city: city ?? this.city,
      visitDate: visitDate ?? this.visitDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      purpose: purpose ?? this.purpose,
      estimatedBudget: estimatedBudget ?? this.estimatedBudget,
      distanceKm: distanceKm ?? this.distanceKm,
      transportMode: transportMode ?? this.transportMode,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      expenses: expenses ?? this.expenses,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'officeName': officeName,
    'city': city,
    'visitDate': visitDate.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
    'purpose': purpose,
    'estimatedBudget': estimatedBudget,
    'distanceKm': distanceKm,
    'transportMode': transportMode.name,
    'status': status.name,
    'notes': notes,
    'tags': tags,
    'expenses': expenses.map((e) => e.toJson()).toList(),
  };

  factory OfficeVisit.fromJson(Map<String, dynamic> json) {
    final rawExpenses = json['expenses'] as List<dynamic>? ?? const [];
    final rawTags = json['tags'] as List<dynamic>? ?? const [];
    return OfficeVisit(
      id: json['id'] as String? ?? '',
      officeName: json['officeName'] as String? ?? 'Office Visit',
      city: json['city'] as String? ?? '',
      visitDate:
          DateTime.tryParse(json['visitDate'] as String? ?? '') ??
          DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'] as String)
          : null,
      purpose: json['purpose'] as String? ?? '',
      estimatedBudget: (json['estimatedBudget'] as num?)?.toDouble() ?? 0.0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      transportMode: TransportMode.fromName(json['transportMode'] as String?),
      status: VisitStatus.fromName(json['status'] as String?),
      notes: json['notes'] as String? ?? '',
      tags: rawTags.whereType<String>().toList(),
      expenses: rawExpenses
          .whereType<Map<String, dynamic>>()
          .map(VisitExpense.fromJson)
          .toList(),
    );
  }
}
