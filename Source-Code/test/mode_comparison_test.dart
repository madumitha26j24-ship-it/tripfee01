import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/core/cost_estimator.dart';
import 'package:tripfee/models/app_settings.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/screens/mode_comparison_screen.dart';

void main() {
  testWidgets('ModeComparisonScreen lists modes, cheapest badge, and returns selection', (
    tester,
  ) async {
    final options = CostEstimator.compareModes(
      oneWayDistanceKm: 120,
      isRoundTrip: true,
      baseRatePerKm: 12,
      days: 1,
      dailyMealAllowance: 600,
      nights: 0,
      hotelRatePerNight: 0,
      parkingAndTolls: 300,
      miscBuffer: 0,
    );

    TransportMode? chosen;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                chosen = await Navigator.of(context).push<TransportMode>(
                  MaterialPageRoute<TransportMode>(
                    builder: (_) => ModeComparisonScreen(
                      options: options,
                      currency: CurrencyOption.byCode('INR'),
                      distanceKm: 240,
                      distanceUnit: DistanceUnit.km,
                    ),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Compare Travel Modes'), findsOneWidget);
    expect(find.text('Cheapest'), findsOneWidget);
    expect(find.text('Bus'), findsOneWidget);

    await tester.tap(find.text('Apply Mode').first);
    await tester.pumpAndSettle();
    expect(chosen, TransportMode.bus);
  });
}
