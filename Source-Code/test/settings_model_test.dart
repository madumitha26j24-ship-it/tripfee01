import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/core/formatters.dart';
import 'package:tripfee/models/app_settings.dart';

void main() {
  test('AppSettings persists budget, tax, unit, and profile fields', () {
    const settings = AppSettings(
      currencyCode: 'USD',
      ratePerKm: 0.65,
      dailyMealAllowance: 45,
      defaultParkingRate: 18,
      monthlyBudgetLimit: 2500,
      defaultTaxRatePercent: 8.5,
      autoRoundTrip: false,
      distanceUnit: DistanceUnit.mi,
      employeeName: 'Priya Nair',
      department: 'Field Engineering',
      themeMode: ThemeMode.dark,
    );

    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.currencyCode, 'USD');
    expect(restored.defaultParkingRate, 18);
    expect(restored.monthlyBudgetLimit, 2500);
    expect(restored.defaultTaxRatePercent, 8.5);
    expect(restored.autoRoundTrip, isFalse);
    expect(restored.distanceUnit, DistanceUnit.mi);
    expect(restored.employeeName, 'Priya Nair');
    expect(restored.department, 'Field Engineering');
    expect(restored.themeMode, ThemeMode.dark);
  });

  test('AppSettings deserializes legacy JSON with safe defaults', () {
    final legacy = AppSettings.fromJson({'currencyCode': 'EUR'});
    expect(legacy.currencyCode, 'EUR');
    expect(legacy.distanceUnit, DistanceUnit.km);
    expect(legacy.autoRoundTrip, isTrue);
    expect(legacy.monthlyBudgetLimit, 0);
    expect(legacy.employeeName, '');
  });

  test('Formatters handles distance units, date ranges, percent, and CSV', () {
    expect(Formatters.distance(100, DistanceUnit.km), '100 km');
    expect(Formatters.distance(100, DistanceUnit.mi), '62.1 mi');
    expect(
      Formatters.compactDateRange(
        DateTime(2026, 12, 10),
        DateTime(2026, 12, 10),
      ),
      '10 Dec 2026',
    );
    expect(
      Formatters.compactDateRange(
        DateTime(2026, 12, 10),
        DateTime(2026, 12, 12),
      ),
      '10 Dec 2026 – 12 Dec 2026',
    );
    expect(Formatters.percent(0.75), '75%');
    expect(Formatters.csvEscape('Hello, "World"'), '"Hello, ""World"""');
    expect(Formatters.csvEscape('Plain'), 'Plain');
  });
}
