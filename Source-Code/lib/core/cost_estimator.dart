import '../models/office_visit.dart';

class TripCostEstimate {
  const TripCostEstimate({
    required this.effectiveDistanceKm,
    required this.travelCost,
    required this.mealCost,
    required this.lodgingCost,
    required this.parkingAndTolls,
    required this.miscBuffer,
    required this.days,
    this.taxRatePercent = 0,
    this.travelers = 1,
  });

  final double effectiveDistanceKm;
  final double travelCost;
  final double mealCost;
  final double lodgingCost;
  final double parkingAndTolls;
  final double miscBuffer;
  final int days;
  final double taxRatePercent;
  final int travelers;

  double get subtotal =>
      travelCost + mealCost + lodgingCost + parkingAndTolls + miscBuffer;

  double get taxAmount => subtotal * (taxRatePercent < 0 ? 0 : taxRatePercent) / 100;

  double get totalEstimatedCost => subtotal + taxAmount;

  double get costPerDay =>
      days <= 0 ? totalEstimatedCost : totalEstimatedCost / days;

  double get costPerTraveler =>
      travelers <= 0 ? totalEstimatedCost : totalEstimatedCost / travelers;

  String toNotesSummary(String currencySymbol) {
    final lines = <String>[
      'Estimated via Tripfee Calculator:',
      '- Distance: ${effectiveDistanceKm.toStringAsFixed(1)} km',
      '- Travel: $currencySymbol${travelCost.toStringAsFixed(2)}',
      '- Meals ($days day${days == 1 ? '' : 's'}): $currencySymbol${mealCost.toStringAsFixed(2)}',
      '- Lodging: $currencySymbol${lodgingCost.toStringAsFixed(2)}',
      '- Parking & Tolls: $currencySymbol${parkingAndTolls.toStringAsFixed(2)}',
      '- Miscellaneous: $currencySymbol${miscBuffer.toStringAsFixed(2)}',
    ];
    if (taxRatePercent > 0) {
      lines.add(
        '- Tax (${taxRatePercent.toStringAsFixed(1)}%): $currencySymbol${taxAmount.toStringAsFixed(2)}',
      );
    }
    if (travelers > 1) {
      lines.add(
        '- Per traveler ($travelers): $currencySymbol${costPerTraveler.toStringAsFixed(2)}',
      );
    }
    return lines.join('\n');
  }
}

class ModeComparisonOption {
  const ModeComparisonOption({
    required this.mode,
    required this.ratePerKm,
    required this.estimate,
    required this.isCheapest,
  });

  final TransportMode mode;
  final double ratePerKm;
  final TripCostEstimate estimate;
  final bool isCheapest;
}

class CostEstimator {
  const CostEstimator._();

  static const Map<TransportMode, double> defaultModeRateMultipliers = {
    TransportMode.bus: 0.35,
    TransportMode.train: 0.5,
    TransportMode.car: 1.0,
    TransportMode.cab: 1.45,
    TransportMode.flight: 2.2,
  };

  static TripCostEstimate calculate({
    required double oneWayDistanceKm,
    required bool isRoundTrip,
    required double ratePerKm,
    required int days,
    required double dailyMealAllowance,
    required int nights,
    required double hotelRatePerNight,
    required double parkingAndTolls,
    required double miscBuffer,
    double taxRatePercent = 0,
    int travelers = 1,
  }) {
    final safeDistance = oneWayDistanceKm < 0 ? 0.0 : oneWayDistanceKm;
    final effectiveDistance = isRoundTrip ? safeDistance * 2 : safeDistance;
    final safeRate = ratePerKm < 0 ? 0.0 : ratePerKm;
    final safeDays = days < 1 ? 1 : days;
    final safeMeals = dailyMealAllowance < 0 ? 0.0 : dailyMealAllowance;
    final safeNights = nights < 0 ? 0 : nights;
    final safeHotel = hotelRatePerNight < 0 ? 0.0 : hotelRatePerNight;
    final safeParking = parkingAndTolls < 0 ? 0.0 : parkingAndTolls;
    final safeMisc = miscBuffer < 0 ? 0.0 : miscBuffer;
    final safeTax = taxRatePercent < 0 ? 0.0 : taxRatePercent;
    final safeTravelers = travelers < 1 ? 1 : travelers;

    return TripCostEstimate(
      effectiveDistanceKm: effectiveDistance,
      travelCost: effectiveDistance * safeRate,
      mealCost: safeDays * safeMeals * safeTravelers,
      lodgingCost: safeNights * safeHotel,
      parkingAndTolls: safeParking,
      miscBuffer: safeMisc,
      days: safeDays,
      taxRatePercent: safeTax,
      travelers: safeTravelers,
    );
  }

  static List<ModeComparisonOption> compareModes({
    required double oneWayDistanceKm,
    required bool isRoundTrip,
    required double baseRatePerKm,
    required int days,
    required double dailyMealAllowance,
    required int nights,
    required double hotelRatePerNight,
    required double parkingAndTolls,
    required double miscBuffer,
    double taxRatePercent = 0,
    int travelers = 1,
  }) {
    final safeBase = baseRatePerKm <= 0 ? 1.0 : baseRatePerKm;
    final raw = defaultModeRateMultipliers.entries.map((entry) {
      final mode = entry.key;
      final modeRate = safeBase * entry.value;
      final modeParking = (mode == TransportMode.car) ? parkingAndTolls : 0.0;
      final estimate = calculate(
        oneWayDistanceKm: oneWayDistanceKm,
        isRoundTrip: isRoundTrip,
        ratePerKm: modeRate,
        days: days,
        dailyMealAllowance: dailyMealAllowance,
        nights: nights,
        hotelRatePerNight: hotelRatePerNight,
        parkingAndTolls: modeParking,
        miscBuffer: miscBuffer,
        taxRatePercent: taxRatePercent,
        travelers: travelers,
      );
      return (mode: mode, ratePerKm: modeRate, estimate: estimate);
    }).toList();

    raw.sort(
      (a, b) => a.estimate.totalEstimatedCost.compareTo(
        b.estimate.totalEstimatedCost,
      ),
    );
    final lowest = raw.first.estimate.totalEstimatedCost;

    return raw
        .map(
          (item) => ModeComparisonOption(
            mode: item.mode,
            ratePerKm: item.ratePerKm,
            estimate: item.estimate,
            isCheapest: (item.estimate.totalEstimatedCost - lowest).abs() < 0.01,
          ),
        )
        .toList();
  }
}
