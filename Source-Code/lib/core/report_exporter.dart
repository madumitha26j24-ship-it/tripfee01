import 'dart:convert';

import '../models/app_settings.dart';
import '../models/office_location.dart';
import '../models/office_visit.dart';
import '../models/trip_template.dart';
import 'formatters.dart';

class TripfeeBackupData {
  const TripfeeBackupData({
    required this.visits,
    required this.offices,
    required this.templates,
    required this.settings,
  });

  final List<OfficeVisit> visits;
  final List<OfficeLocation> offices;
  final List<TripTemplate> templates;
  final AppSettings settings;
}

class ReportExporter {
  const ReportExporter._();

  static const int backupSchemaVersion = 2;

  static String buildCsv({required List<OfficeVisit> visits}) {
    final buffer = StringBuffer()
      ..writeln(
        'VisitID,Office,City,StartDate,EndDate,Status,Transport,DistanceKm,'
        'EstimatedBudget,ExpenseTitle,Category,Amount,ExpenseDate,PaidBy,'
        'ReimbursementStatus,ReceiptRef,Note',
      );

    for (final visit in visits) {
      final start = Formatters.compactDate(visit.visitDate);
      final end = Formatters.compactDate(visit.effectiveEndDate);
      if (visit.expenses.isEmpty) {
        buffer.writeln(
          [
            visit.id,
            visit.officeName,
            visit.city,
            start,
            end,
            visit.status.label,
            visit.transportMode.label,
            visit.distanceKm.toStringAsFixed(1),
            visit.estimatedBudget.toStringAsFixed(2),
            '',
            '',
            '0.00',
            '',
            '',
            '',
            '',
            visit.notes,
          ].map(Formatters.csvEscape).join(','),
        );
      } else {
        for (final exp in visit.expenses) {
          buffer.writeln(
            [
              visit.id,
              visit.officeName,
              visit.city,
              start,
              end,
              visit.status.label,
              visit.transportMode.label,
              visit.distanceKm.toStringAsFixed(1),
              visit.estimatedBudget.toStringAsFixed(2),
              exp.title,
              exp.category.label,
              exp.amount.toStringAsFixed(2),
              Formatters.compactDate(exp.date),
              exp.paidBy,
              exp.reimbursementStatus.label,
              exp.receiptRef,
              exp.note,
            ].map(Formatters.csvEscape).join(','),
          );
        }
      }
    }
    return buffer.toString();
  }

  static String buildJsonBackup({
    required List<OfficeVisit> visits,
    required List<OfficeLocation> offices,
    required List<TripTemplate> customTemplates,
    required AppSettings settings,
  }) {
    final payload = {
      'app': 'Tripfee',
      'schemaVersion': backupSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'offices': offices.map((o) => o.toJson()).toList(),
      'templates': customTemplates.map((t) => t.toJson()).toList(),
      'visits': visits.map((v) => v.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static TripfeeBackupData parseJsonBackup(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup JSON must be an object.');
    }
    final rawVisits = decoded['visits'];
    final rawOffices = decoded['offices'];
    final rawTemplates = decoded['templates'];
    final rawSettings = decoded['settings'];

    return TripfeeBackupData(
      visits: rawVisits is List
          ? rawVisits
                .whereType<Map<String, dynamic>>()
                .map(OfficeVisit.fromJson)
                .toList()
          : const [],
      offices: rawOffices is List
          ? rawOffices
                .whereType<Map<String, dynamic>>()
                .map(OfficeLocation.fromJson)
                .toList()
          : const [],
      templates: rawTemplates is List
          ? rawTemplates
                .whereType<Map<String, dynamic>>()
                .map(TripTemplate.fromJson)
                .toList()
          : const [],
      settings: rawSettings is Map<String, dynamic>
          ? AppSettings.fromJson(rawSettings)
          : const AppSettings(),
    );
  }
}
