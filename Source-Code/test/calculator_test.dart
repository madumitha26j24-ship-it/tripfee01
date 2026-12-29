import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/core/cost_estimator.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/main.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  test('CostEstimator computes round-trip, lodging, meals, and daily cost', () {
    final estimate = CostEstimator.calculate(
      oneWayDistanceKm: 100,
      isRoundTrip: true,
      ratePerKm: 10,
      days: 2,
      dailyMealAllowance: 500,
      nights: 1,
      hotelRatePerNight: 2500,
      parkingAndTolls: 300,
      miscBuffer: 200,
    );

    expect(estimate.effectiveDistanceKm, 200);
    expect(estimate.travelCost, 2000);
    expect(estimate.mealCost, 1000);
    expect(estimate.lodgingCost, 2500);
    expect(estimate.totalEstimatedCost, 6000);
    expect(estimate.costPerDay, 3000);
  });

  test('CostEstimator handles tax, traveler split, and mode comparison', () {
    final estimate = CostEstimator.calculate(
      oneWayDistanceKm: 50,
      isRoundTrip: true,
      ratePerKm: 10,
      days: 1,
      dailyMealAllowance: 500,
      nights: 0,
      hotelRatePerNight: 0,
      parkingAndTolls: 0,
      miscBuffer: 0,
      taxRatePercent: 10,
      travelers: 2,
    );

    // Travel = 1000, Meals = 500 * 2 = 1000, Subtotal = 2000, Tax = 200, Total = 2200
    expect(estimate.subtotal, 2000);
    expect(estimate.taxAmount, 200);
    expect(estimate.totalEstimatedCost, 2200);
    expect(estimate.costPerTraveler, 1100);
    expect(estimate.toNotesSummary('₹'), contains('Tax (10.0%)'));

    final comparison = CostEstimator.compareModes(
      oneWayDistanceKm: 100,
      isRoundTrip: true,
      baseRatePerKm: 12,
      days: 1,
      dailyMealAllowance: 500,
      nights: 0,
      hotelRatePerNight: 0,
      parkingAndTolls: 300,
      miscBuffer: 0,
    );

    expect(comparison.length, 5);
    expect(comparison.first.mode, TransportMode.bus);
    expect(comparison.first.isCheapest, isTrue);
    expect(comparison.last.mode, TransportMode.flight);
  });

  testWidgets('Overview shows summary metrics and category spending', (
    tester,
  ) async {
    final controller = TripfeeController(
      storage: InMemoryVisitStorage(
        initialVisits: [
          OfficeVisit(
            id: 'v1',
            officeName: 'Mumbai HQ',
            city: 'Mumbai',
            visitDate: DateTime(2026, 12, 28),
            purpose: 'Annual review',
            estimatedBudget: 10000,
            expenses: [
              VisitExpense(
                id: 'e1',
                title: 'Flight',
                category: ExpenseCategory.transport,
                amount: 4500,
                date: DateTime(2026, 12, 28),
              ),
              VisitExpense(
                id: 'e2',
                title: 'Dinner',
                category: ExpenseCategory.meals,
                amount: 1000,
                date: DateTime(2026, 12, 28),
              ),
            ],
          ),
        ],
      ),
    );

    await tester.pumpWidget(TripfeeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Total Office Visit Spend'), findsOneWidget);
    expect(find.text('₹5,500.00'), findsOneWidget);
    expect(find.text('Budget: ₹10,000.00'), findsOneWidget);
    expect(find.text('Left: ₹4,500.00'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Meals'), findsOneWidget);
  });

  testWidgets('Calculator saves estimate as a new planned office visit', (
    tester,
  ) async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    await tester.pumpWidget(TripfeeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();

    // Defaults: 120 km round-trip (240 km) * 12 = 2880 + 1 day * 600 meals = 3480.
    expect(find.text('₹3,480.00'), findsWidgets);

    await tester.tap(find.text('Save as Office Visit'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Office Name *'),
      'Coimbatore Branch',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'City *'),
      'Coimbatore',
    );
    await tester.tap(find.text('Save Visit'));
    await tester.pumpAndSettle();

    expect(controller.visits.length, 1);
    expect(controller.visits.first.officeName, 'Coimbatore Branch');
    expect(controller.visits.first.estimatedBudget, 3480);
    expect(find.text('Coimbatore Branch'), findsOneWidget);
  });

  testWidgets('Calculator applies a built-in trip template and saves custom preset', (
    tester,
  ) async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    await tester.pumpWidget(TripfeeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Local Day Visit'));
    await tester.pumpAndSettle();

    // Local Day Visit: 25km round-trip (50) * 12 = 600 + 600 meals + 150 parking + 100 misc = 1450.
    expect(find.text('₹1,450.00'), findsWidgets);

    await tester.tap(find.text('Save Preset'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Template Name'),
      'City Drop-in',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(controller.customTemplates.length, 1);
    expect(controller.customTemplates.first.name, 'City Drop-in');
  });
}
