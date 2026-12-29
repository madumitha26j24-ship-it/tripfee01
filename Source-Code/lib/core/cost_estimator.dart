class TripCostEstimate {
  const TripCostEstimate({
    required this.effectiveDistanceKm,
    required this.travelCost,
    required this.mealCost,
    required this.lodgingCost,
    required this.parkingAndTolls,
    required this.miscBuffer,
    required this.days,
  });

  final double effectiveDistanceKm;
  final double travelCost;
  final double mealCost;
  final double lodgingCost;
  final double parkingAndTolls;
  final double miscBuffer;
  final int days;

  double get totalEstimatedCost =>
      travelCost + mealCost + lodgingCost + parkingAndTolls + miscBuffer;

  double get costPerDay => days <= 0 ? totalEstimatedCost : totalEstimatedCost / days;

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
    return lines.join('\n');
  }
}

class CostEstimator {
  const CostEstimator._();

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

    return TripCostEstimate(
      effectiveDistanceKm: effectiveDistance,
      travelCost: effectiveDistance * safeRate,
      mealCost: safeDays * safeMeals,
      lodgingCost: safeNights * safeHotel,
      parkingAndTolls: safeParking,
      miscBuffer: safeMisc,
      days: safeDays,
    );
  }
}
