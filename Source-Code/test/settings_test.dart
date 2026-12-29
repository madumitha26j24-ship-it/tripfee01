import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/main.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  testWidgets('Settings updates default rates, theme, and clears data', (
    tester,
  ) async {
    final controller = TripfeeController(
      storage: InMemoryVisitStorage(
        initialVisits: [
          OfficeVisit(
            id: 'v1',
            officeName: 'Jaipur Office',
            city: 'Jaipur',
            visitDate: DateTime(2026, 12, 25),
            purpose: 'Site inspection',
            estimatedBudget: 3500,
          ),
        ],
      ),
    );

    await tester.pumpWidget(TripfeeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Switch theme to Dark.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.dark);

    final listScrollable = find.byType(Scrollable).first;

    // Update default rates.
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Rate / km (₹)'),
      200,
      scrollable: listScrollable,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rate / km (₹)'),
      '15',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Meal / day (₹)'),
      '750',
    );
    await tester.scrollUntilVisible(
      find.text('Save Default Rates'),
      200,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.text('Save Default Rates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Default Rates'));
    await tester.pumpAndSettle();
    expect(controller.settings.ratePerKm, 15);
    expect(controller.settings.dailyMealAllowance, 750);

    // Preview summary report.
    await tester.scrollUntilVisible(
      find.text('Preview Summary Report'),
      200,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.text('Preview Summary Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview Summary Report'));
    await tester.pumpAndSettle();
    expect(find.text('Cost Summary Report'), findsOneWidget);
    expect(find.textContaining('Jaipur Office'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Clear all data with confirmation.
    await tester.scrollUntilVisible(
      find.text('Clear All Data'),
      200,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.text('Clear All Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear All Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    expect(controller.visits, isEmpty);
    expect(controller.settings.themeMode, ThemeMode.system);
  });
}
