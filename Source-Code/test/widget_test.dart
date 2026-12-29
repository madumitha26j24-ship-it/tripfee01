import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/core/formatters.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/main.dart';
import 'package:tripfee/models/app_settings.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  test('OfficeVisit serializes and calculates budget metrics', () {
    final visit = OfficeVisit(
      id: 'v1',
      officeName: 'Bengaluru HQ',
      city: 'Bengaluru',
      visitDate: DateTime(2026, 12, 29),
      purpose: 'Quarterly planning',
      estimatedBudget: 5000,
      distanceKm: 120,
      transportMode: TransportMode.train,
      expenses: [
        VisitExpense(
          id: 'e1',
          title: 'Train ticket',
          category: ExpenseCategory.transport,
          amount: 1250,
          date: DateTime(2026, 12, 29),
        ),
        VisitExpense(
          id: 'e2',
          title: 'Lunch',
          category: ExpenseCategory.meals,
          amount: 550,
          date: DateTime(2026, 12, 29),
        ),
      ],
    );

    final restored = OfficeVisit.fromJson(visit.toJson());
    expect(restored.officeName, 'Bengaluru HQ');
    expect(restored.totalActualCost, 1800);
    expect(restored.remainingBudget, 3200);
    expect(restored.isOverBudget, isFalse);
    expect(restored.expenses.length, 2);
  });

  test('Formatters format currency and date cleanly', () {
    final inr = CurrencyOption.byCode('INR');
    expect(Formatters.currency(12500.5, inr), '₹12,500.50');
    expect(Formatters.compactDate(DateTime(2026, 1, 5)), '05 Jan 2026');
    expect(Formatters.distance(45), '45 km');
  });

  testWidgets('TripfeeApp renders visits tab and filters visits', (
    tester,
  ) async {
    final storage = InMemoryVisitStorage(
      initialVisits: [
        OfficeVisit(
          id: 'v1',
          officeName: 'Hyderabad Hub',
          city: 'Hyderabad',
          visitDate: DateTime(2026, 12, 28),
          purpose: 'Client onboarding',
          estimatedBudget: 6000,
          status: VisitStatus.planned,
        ),
        OfficeVisit(
          id: 'v2',
          officeName: 'Kochi Branch',
          city: 'Kochi',
          visitDate: DateTime(2026, 12, 10),
          purpose: 'IT audit',
          estimatedBudget: 4500,
          status: VisitStatus.completed,
        ),
      ],
    );
    final controller = TripfeeController(storage: storage);

    await tester.pumpWidget(TripfeeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Visits'));
    await tester.pumpAndSettle();

    expect(find.text('Hyderabad Hub'), findsOneWidget);
    expect(find.text('Kochi Branch'), findsOneWidget);

    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Kochi Branch'), findsOneWidget);
    expect(find.text('Hyderabad Hub'), findsNothing);

    await tester.tap(find.text('Kochi Branch'));
    await tester.pumpAndSettle();
    expect(find.text('Expenses (0)'), findsOneWidget);
  });

  testWidgets('User can create a new visit from Visits tab', (tester) async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    await tester.pumpWidget(TripfeeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Visits'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Visit'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Office Name *'),
      'Delhi Office',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'City / Location *'),
      'New Delhi',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Budget (₹) *'),
      '8500',
    );

    await tester.scrollUntilVisible(
      find.text('Create Visit'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Create Visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Visit'));
    await tester.pumpAndSettle();

    expect(find.text('Delhi Office'), findsOneWidget);
    expect(controller.visits.length, 1);
  });
}
