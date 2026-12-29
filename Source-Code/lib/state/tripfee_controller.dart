import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../core/report_exporter.dart';
import '../data/sample_data.dart';
import '../data/visit_storage.dart';
import '../models/app_settings.dart';
import '../models/expense.dart';
import '../models/office_location.dart';
import '../models/office_visit.dart';
import '../models/trip_template.dart';

class TripfeeController extends ChangeNotifier {
  TripfeeController({required this._storage});

  final VisitStorage _storage;
  List<OfficeVisit> _visits = [];
  List<OfficeLocation> _offices = [];
  List<TripTemplate> _customTemplates = [];
  AppSettings _settings = const AppSettings();
  bool _isLoading = false;
  int _idSequence = 0;

  List<OfficeVisit> get visits => List.unmodifiable(_visits);
  List<OfficeLocation> get offices => List.unmodifiable(_offices);
  List<OfficeLocation> get favoriteOffices =>
      _offices.where((o) => o.isFavorite).toList();
  List<TripTemplate> get customTemplates =>
      List.unmodifiable(_customTemplates);
  List<TripTemplate> get templates =>
      List.unmodifiable([...TripTemplate.builtInDefaults, ..._customTemplates]);
  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  int get plannedCount =>
      _visits.where((v) => v.status == VisitStatus.planned).length;

  int get inProgressCount =>
      _visits.where((v) => v.status == VisitStatus.inProgress).length;

  int get completedCount =>
      _visits.where((v) => v.status == VisitStatus.completed).length;

  int get cancelledCount =>
      _visits.where((v) => v.status == VisitStatus.cancelled).length;

  List<OfficeVisit> get upcomingVisits {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcoming = _visits.where((v) {
      final visitDay = DateTime(
        v.visitDate.year,
        v.visitDate.month,
        v.visitDate.day,
      );
      return v.status.isActive && !visitDay.isBefore(today);
    }).toList();
    upcoming.sort((a, b) => a.visitDate.compareTo(b.visitDate));
    return upcoming;
  }

  List<String> get allTags {
    final set = <String>{};
    for (final visit in _visits) {
      set.addAll(visit.tags);
    }
    final list = set.toList()..sort();
    return list;
  }

  double get totalEstimatedBudget =>
      _visits.fold<double>(0.0, (sum, v) => sum + v.estimatedBudget);

  double get totalActualSpend =>
      _visits.fold<double>(0.0, (sum, v) => sum + v.totalActualCost);

  double get totalRemainingBudget => totalEstimatedBudget - totalActualSpend;

  double get totalPendingReimbursement =>
      _visits.fold<double>(0.0, (sum, v) => sum + v.pendingReimbursementTotal);

  double get totalSubmittedReimbursement => _visits.fold<double>(
    0.0,
    (sum, v) => sum + v.submittedReimbursementTotal,
  );

  double get totalReimbursed =>
      _visits.fold<double>(0.0, (sum, v) => sum + v.reimbursedTotal);

  double monthlySpendFor(DateTime month) {
    return _visits
        .where(
          (v) => v.visitDate.year == month.year && v.visitDate.month == month.month,
        )
        .fold<double>(0.0, (sum, v) => sum + v.totalActualCost);
  }

  double monthlyBudgetFor(DateTime month) {
    return _visits
        .where(
          (v) => v.visitDate.year == month.year && v.visitDate.month == month.month,
        )
        .fold<double>(0.0, (sum, v) => sum + v.estimatedBudget);
  }

  Map<ExpenseCategory, double> get categoryTotals {
    final map = <ExpenseCategory, double>{};
    for (final visit in _visits) {
      for (final expense in visit.expenses) {
        map[expense.category] = (map[expense.category] ?? 0) + expense.amount;
      }
    }
    return map;
  }

  String generateId(String prefix) {
    _idSequence += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idSequence';
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final loadedVisits = await _storage.loadVisits();
      final loadedOffices = await _storage.loadOffices();
      final loadedTemplates = await _storage.loadTemplates();
      final loadedSettings = await _storage.loadSettings();
      _visits = _sortVisits(loadedVisits);
      _offices = _sortOffices(loadedOffices);
      _customTemplates = loadedTemplates;
      _settings = loadedSettings;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<TripTemplate> addTemplate(TripTemplate template) async {
    final created = template.id.isEmpty
        ? template.copyWith(id: generateId('tpl'), isBuiltIn: false)
        : template.copyWith(isBuiltIn: false);
    _customTemplates = [created, ..._customTemplates];
    notifyListeners();
    await _storage.saveTemplates(_customTemplates);
    return created;
  }

  Future<void> deleteTemplate(String templateId) async {
    _customTemplates = _customTemplates
        .where((t) => t.id != templateId)
        .toList();
    notifyListeners();
    await _storage.saveTemplates(_customTemplates);
  }

  OfficeLocation? officeById(String id) {
    for (final office in _offices) {
      if (office.id == id) return office;
    }
    return null;
  }

  Future<OfficeLocation> addOffice(OfficeLocation office) async {
    final created = office.id.isEmpty
        ? office.copyWith(id: generateId('office'))
        : office;
    _offices = _sortOffices([created, ..._offices]);
    notifyListeners();
    await _storage.saveOffices(_offices);
    return created;
  }

  Future<void> updateOffice(OfficeLocation updated) async {
    final index = _offices.indexWhere((o) => o.id == updated.id);
    if (index == -1) return;
    final next = List<OfficeLocation>.from(_offices);
    next[index] = updated;
    _offices = _sortOffices(next);
    notifyListeners();
    await _storage.saveOffices(_offices);
  }

  Future<void> deleteOffice(String officeId) async {
    _offices = _offices.where((o) => o.id != officeId).toList();
    notifyListeners();
    await _storage.saveOffices(_offices);
  }

  Future<void> toggleOfficeFavorite(String officeId) async {
    final office = officeById(officeId);
    if (office == null) return;
    await updateOffice(office.copyWith(isFavorite: !office.isFavorite));
  }

  OfficeVisit? visitById(String id) {
    for (final visit in _visits) {
      if (visit.id == id) return visit;
    }
    return null;
  }

  Future<OfficeVisit> addVisit(OfficeVisit visit) async {
    final created = visit.id.isEmpty
        ? visit.copyWith(id: generateId('visit'))
        : visit;
    _visits = _sortVisits([created, ..._visits]);
    notifyListeners();
    await _storage.saveVisits(_visits);
    return created;
  }

  Future<void> updateVisit(OfficeVisit updated) async {
    final index = _visits.indexWhere((v) => v.id == updated.id);
    if (index == -1) return;
    final next = List<OfficeVisit>.from(_visits);
    next[index] = updated;
    _visits = _sortVisits(next);
    notifyListeners();
    await _storage.saveVisits(_visits);
  }

  Future<void> deleteVisit(String visitId) async {
    _visits = _visits.where((v) => v.id != visitId).toList();
    notifyListeners();
    await _storage.saveVisits(_visits);
  }

  Future<void> toggleVisitStatus(String visitId) async {
    final visit = visitById(visitId);
    if (visit == null) return;
    final nextStatus = visit.status == VisitStatus.completed
        ? VisitStatus.planned
        : VisitStatus.completed;
    await updateVisit(visit.copyWith(status: nextStatus));
  }

  Future<void> setVisitStatus(String visitId, VisitStatus status) async {
    final visit = visitById(visitId);
    if (visit == null || visit.status == status) return;
    await updateVisit(visit.copyWith(status: status));
  }

  Future<OfficeVisit?> duplicateVisit(String visitId) async {
    final source = visitById(visitId);
    if (source == null) return null;
    final duplicated = OfficeVisit(
      id: '',
      officeName: source.officeName,
      city: source.city,
      visitDate: DateTime.now(),
      endDate: source.isMultiDay
          ? DateTime.now().add(Duration(days: source.durationDays - 1))
          : null,
      purpose: source.purpose,
      estimatedBudget: source.estimatedBudget,
      distanceKm: source.distanceKm,
      transportMode: source.transportMode,
      status: VisitStatus.planned,
      notes: source.notes,
      tags: List<String>.from(source.tags),
      expenses: const [],
    );
    return addVisit(duplicated);
  }

  Future<void> addExpense(String visitId, VisitExpense expense) async {
    final visit = visitById(visitId);
    if (visit == null) return;
    final created = expense.id.isEmpty
        ? expense.copyWith(id: generateId('exp'))
        : expense;
    final nextExpenses = [created, ...visit.expenses]
      ..sort((a, b) => b.date.compareTo(a.date));
    await updateVisit(visit.copyWith(expenses: nextExpenses));
  }

  Future<void> updateExpense(String visitId, VisitExpense updated) async {
    final visit = visitById(visitId);
    if (visit == null) return;
    final nextExpenses =
        visit.expenses
            .map((e) => e.id == updated.id ? updated : e)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    await updateVisit(visit.copyWith(expenses: nextExpenses));
  }

  Future<void> deleteExpense(String visitId, String expenseId) async {
    final visit = visitById(visitId);
    if (visit == null) return;
    final nextExpenses = visit.expenses
        .where((e) => e.id != expenseId)
        .toList();
    await updateVisit(visit.copyWith(expenses: nextExpenses));
  }

  Future<void> bulkUpdateReimbursementStatus(
    String visitId,
    ReimbursementStatus status,
  ) async {
    final visit = visitById(visitId);
    if (visit == null) return;
    final nextExpenses = visit.expenses
        .map(
          (e) => e.reimbursementStatus.isReimbursable
              ? e.copyWith(reimbursementStatus: status)
              : e,
        )
        .toList();
    await updateVisit(visit.copyWith(expenses: nextExpenses));
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> loadSampleData() async {
    final existingOfficeIds = _offices.map((o) => o.id).toSet();
    final existingVisitIds = _visits.map((v) => v.id).toSet();
    final newOffices = SampleData.offices()
        .where((o) => !existingOfficeIds.contains(o.id))
        .toList();
    final newVisits = SampleData.visits()
        .where((v) => !existingVisitIds.contains(v.id))
        .toList();
    _offices = _sortOffices([..._offices, ...newOffices]);
    _visits = _sortVisits([..._visits, ...newVisits]);
    notifyListeners();
    await _storage.saveOffices(_offices);
    await _storage.saveVisits(_visits);
  }

  Future<void> clearAll() async {
    _visits = [];
    _offices = [];
    _customTemplates = [];
    _settings = const AppSettings();
    notifyListeners();
    await _storage.clearAll();
  }

  String buildCsvReport() => ReportExporter.buildCsv(visits: _visits);

  String buildJsonBackup() => ReportExporter.buildJsonBackup(
    visits: _visits,
    offices: _offices,
    customTemplates: _customTemplates,
    settings: _settings,
  );

  Future<int> restoreFromJsonBackup(String rawJson) async {
    final backup = ReportExporter.parseJsonBackup(rawJson);
    _visits = _sortVisits(backup.visits);
    _offices = _sortOffices(backup.offices);
    _customTemplates = backup.templates;
    _settings = backup.settings;
    notifyListeners();
    await _storage.saveVisits(_visits);
    await _storage.saveOffices(_offices);
    await _storage.saveTemplates(_customTemplates);
    await _storage.saveSettings(_settings);
    return _visits.length;
  }

  String buildSummaryReport() {
    final currency = _settings.currency;
    final buffer = StringBuffer()
      ..writeln('Tripfee - Office Visit Cost Summary')
      ..writeln('===================================');
    if (_settings.employeeName.isNotEmpty) {
      buffer.writeln('Employee: ${_settings.employeeName}');
    }
    if (_settings.department.isNotEmpty) {
      buffer.writeln('Department: ${_settings.department}');
    }
    buffer
      ..writeln('Total Visits: ${_visits.length}')
      ..writeln(
        'Planned: $plannedCount | In Progress: $inProgressCount | '
        'Completed: $completedCount',
      )
      ..writeln(
        'Total Budget: ${Formatters.currency(totalEstimatedBudget, currency)}',
      )
      ..writeln(
        'Total Spent: ${Formatters.currency(totalActualSpend, currency)}',
      )
      ..writeln(
        'Remaining: ${Formatters.currency(totalRemainingBudget, currency)}',
      )
      ..writeln(
        'Claims — Pending: ${Formatters.currency(totalPendingReimbursement, currency)} | '
        'Submitted: ${Formatters.currency(totalSubmittedReimbursement, currency)} | '
        'Reimbursed: ${Formatters.currency(totalReimbursed, currency)}',
      );

    if (_visits.isEmpty) {
      buffer.writeln('\nNo office visits recorded.');
      return buffer.toString();
    }

    buffer.writeln('\nVisits:');
    for (final visit in _visits) {
      buffer
        ..writeln(
          '- ${visit.officeName} (${visit.city}) | '
          '${Formatters.compactDate(visit.visitDate)} | ${visit.status.label}',
        )
        ..writeln(
          '  Budget: ${Formatters.currency(visit.estimatedBudget, currency)} | '
          'Spent: ${Formatters.currency(visit.totalActualCost, currency)} | '
          'Expenses: ${visit.expenses.length}',
        );
      for (final exp in visit.expenses) {
        buffer.writeln(
          '    * ${exp.title} [${exp.category.label}]: '
          '${Formatters.currency(exp.amount, currency)}',
        );
      }
    }
    return buffer.toString();
  }

  List<OfficeVisit> _sortVisits(List<OfficeVisit> input) {
    final copy = List<OfficeVisit>.from(input);
    copy.sort((a, b) => b.visitDate.compareTo(a.visitDate));
    return copy;
  }

  List<OfficeLocation> _sortOffices(List<OfficeLocation> input) {
    final copy = List<OfficeLocation>.from(input);
    copy.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return copy;
  }
}
