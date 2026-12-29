import 'office_visit.dart';

class TripTemplate {
  const TripTemplate({
    required this.id,
    required this.name,
    this.oneWayDistanceKm = 0,
    this.isRoundTrip = true,
    this.days = 1,
    this.nights = 0,
    this.hotelRatePerNight = 0,
    this.parkingAndTolls = 0,
    this.miscBuffer = 0,
    this.transportMode = TransportMode.car,
    this.isBuiltIn = false,
  });

  final String id;
  final String name;
  final double oneWayDistanceKm;
  final bool isRoundTrip;
  final int days;
  final int nights;
  final double hotelRatePerNight;
  final double parkingAndTolls;
  final double miscBuffer;
  final TransportMode transportMode;
  final bool isBuiltIn;

  static const List<TripTemplate> builtInDefaults = [
    TripTemplate(
      id: 'tpl_local_day',
      name: 'Local Day Visit',
      oneWayDistanceKm: 25,
      isRoundTrip: true,
      days: 1,
      nights: 0,
      parkingAndTolls: 150,
      miscBuffer: 100,
      transportMode: TransportMode.cab,
      isBuiltIn: true,
    ),
    TripTemplate(
      id: 'tpl_regional_drive',
      name: 'Regional Drive',
      oneWayDistanceKm: 120,
      isRoundTrip: true,
      days: 1,
      nights: 0,
      parkingAndTolls: 450,
      miscBuffer: 250,
      transportMode: TransportMode.car,
      isBuiltIn: true,
    ),
    TripTemplate(
      id: 'tpl_overnight_audit',
      name: 'Overnight Audit',
      oneWayDistanceKm: 220,
      isRoundTrip: true,
      days: 2,
      nights: 1,
      hotelRatePerNight: 3500,
      parkingAndTolls: 600,
      miscBuffer: 500,
      transportMode: TransportMode.train,
      isBuiltIn: true,
    ),
    TripTemplate(
      id: 'tpl_client_onsite',
      name: '3-Day Client Onsite',
      oneWayDistanceKm: 350,
      isRoundTrip: true,
      days: 3,
      nights: 2,
      hotelRatePerNight: 4200,
      parkingAndTolls: 900,
      miscBuffer: 1000,
      transportMode: TransportMode.flight,
      isBuiltIn: true,
    ),
  ];

  TripTemplate copyWith({
    String? id,
    String? name,
    double? oneWayDistanceKm,
    bool? isRoundTrip,
    int? days,
    int? nights,
    double? hotelRatePerNight,
    double? parkingAndTolls,
    double? miscBuffer,
    TransportMode? transportMode,
    bool? isBuiltIn,
  }) {
    return TripTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      oneWayDistanceKm: oneWayDistanceKm ?? this.oneWayDistanceKm,
      isRoundTrip: isRoundTrip ?? this.isRoundTrip,
      days: days ?? this.days,
      nights: nights ?? this.nights,
      hotelRatePerNight: hotelRatePerNight ?? this.hotelRatePerNight,
      parkingAndTolls: parkingAndTolls ?? this.parkingAndTolls,
      miscBuffer: miscBuffer ?? this.miscBuffer,
      transportMode: transportMode ?? this.transportMode,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'oneWayDistanceKm': oneWayDistanceKm,
    'isRoundTrip': isRoundTrip,
    'days': days,
    'nights': nights,
    'hotelRatePerNight': hotelRatePerNight,
    'parkingAndTolls': parkingAndTolls,
    'miscBuffer': miscBuffer,
    'transportMode': transportMode.name,
    'isBuiltIn': isBuiltIn,
  };

  factory TripTemplate.fromJson(Map<String, dynamic> json) {
    return TripTemplate(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Custom Template',
      oneWayDistanceKm: (json['oneWayDistanceKm'] as num?)?.toDouble() ?? 0.0,
      isRoundTrip: json['isRoundTrip'] as bool? ?? true,
      days: (json['days'] as num?)?.toInt() ?? 1,
      nights: (json['nights'] as num?)?.toInt() ?? 0,
      hotelRatePerNight:
          (json['hotelRatePerNight'] as num?)?.toDouble() ?? 0.0,
      parkingAndTolls: (json['parkingAndTolls'] as num?)?.toDouble() ?? 0.0,
      miscBuffer: (json['miscBuffer'] as num?)?.toDouble() ?? 0.0,
      transportMode: TransportMode.fromName(json['transportMode'] as String?),
      isBuiltIn: json['isBuiltIn'] as bool? ?? false,
    );
  }
}
