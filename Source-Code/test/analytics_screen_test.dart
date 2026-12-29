import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/screens/analytics_screen.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  testWidgets('AnalyticsScreen renders monthly, mode, and city breakdowns', (
    tester,
  ) async {
    final controller = TripfeeController(
      storage: InMemoryVisitStorage(
        initialVisits: [
          OfficeVisit(
            id: 'v1',
            officeName: 'Mumbai HQ',
            city: 'Mumbai',
            visitDate: DateTime(2026, 12, 10),
            purpose: 'Review',
            estimatedBudget: 6000,
            distanceKm: 100,
            transportMode: TransportMode.flight,
            expenses: [
              VisitExpense(
                id: 'e1',
                title: 'Airfare',
                category: ExpenseCategory.transport,
                amount: 4000,
                date: DateTime(2026, 12, 10),
              ),
            ],
          ),
          OfficeVisit(
            id: 'v2',
            officeName: 'Pune Branch',
            city: 'Pune',
            visitDate: DateTime(2026, 11, 15),
            purpose: 'Audit',
            estimatedBudget: 3000,
            distanceKm: 150,
            transportMode: TransportMode.car,
            expenses: [
              VisitExpense(
                id: 'e2',
                title: 'Fuel',
                category: ExpenseCategory.fuel,
                amount: 2000,
                date: DateTime(2026, 11, 15),
              ),
            ],
          ),
        ],
      ),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(home: AnalyticsScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cost Analytics'), findsOneWidget);
    expect(find.text('₹3,000.00'), findsOneWidget); // Avg / Visit
    expect(find.text('250 km'), findsOneWidget);
    expect(find.text('Dec 2026'), findsOneWidget);
    expect(find.text('Nov 2026'), findsOneWidget);
    expect(find.text('Flight'), findsOneWidget);
    expect(find.text('Mumbai'), findsOneWidget);
  });
}
