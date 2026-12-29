import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/core/report_exporter.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/app_settings.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_location.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/models/trip_template.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  test('ReportExporter produces valid CSV and round-trips JSON backup', () async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    await controller.updateSettings(
      const AppSettings(
        currencyCode: 'USD',
        employeeName: 'Arjun Patel',
        department: 'Operations',
      ),
    );
    await controller.addOffice(
      const OfficeLocation(id: '', name: 'Austin Hub', city: 'Austin'),
    );
    await controller.addTemplate(
      const TripTemplate(id: '', name: 'Quarterly Sync', oneWayDistanceKm: 80),
    );
    final visit = await controller.addVisit(
      OfficeVisit(
        id: '',
        officeName: 'Austin Hub',
        city: 'Austin',
        visitDate: DateTime(2026, 12, 15),
        purpose: 'Q4 review',
        estimatedBudget: 1200,
      ),
    );
    await controller.addExpense(
      visit.id,
      VisitExpense(
        id: '',
        title: 'Hotel, Downtown',
        category: ExpenseCategory.lodging,
        amount: 450,
        date: DateTime(2026, 12, 15),
        receiptRef: 'HTL-99',
      ),
    );

    final csv = controller.buildCsvReport();
    expect(csv, contains('VisitID,Office,City'));
    expect(csv, contains('"Hotel, Downtown"'));
    expect(csv, contains('HTL-99'));

    final summary = controller.buildSummaryReport();
    expect(summary, contains('Employee: Arjun Patel'));
    expect(summary, contains('Department: Operations'));

    final json = controller.buildJsonBackup();
    final target = TripfeeController(storage: InMemoryVisitStorage());
    final restoredCount = await target.restoreFromJsonBackup(json);
    expect(restoredCount, 1);
    expect(target.offices.length, 1);
    expect(target.customTemplates.length, 1);
    expect(target.settings.employeeName, 'Arjun Patel');

    expect(
      () => ReportExporter.parseJsonBackup('not-json'),
      throwsFormatException,
    );
  });
}
