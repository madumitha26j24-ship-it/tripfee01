import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/core/formatters.dart';
import 'package:tripfee/main.dart';
import 'package:tripfee/models/app_settings.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';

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

  testWidgets('TripfeeApp renders navigation shell and switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const TripfeeApp());

    expect(find.text('Tripfee · Overview'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Visits'));
    await tester.pumpAndSettle();
    expect(find.text('Tripfee · Visits'), findsOneWidget);

    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();
    expect(find.text('Tripfee · Calculator'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Tripfee · Settings'), findsOneWidget);
  });
}
