import 'package:material_ui/material_ui.dart';

class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
  });

  final String code;
  final String symbol;
  final String name;

  static const List<CurrencyOption> supported = [
    CurrencyOption(code: 'INR', symbol: '₹', name: 'Indian Rupee'),
    CurrencyOption(code: 'USD', symbol: '\$', name: 'US Dollar'),
    CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro'),
    CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound'),
    CurrencyOption(code: 'JPY', symbol: '¥', name: 'Japanese Yen'),
  ];

  static CurrencyOption byCode(String code) {
    return supported.firstWhere(
      (option) => option.code == code,
      orElse: () => supported.first,
    );
  }
}

enum DistanceUnit {
  km('km', 'Kilometers'),
  mi('mi', 'Miles');

  const DistanceUnit(this.symbol, this.label);

  final String symbol;
  final String label;

  double fromKm(double km) => this == DistanceUnit.mi ? km * 0.621371 : km;

  static DistanceUnit fromName(String? value) {
    return DistanceUnit.values.firstWhere(
      (unit) => unit.name == value,
      orElse: () => DistanceUnit.km,
    );
  }
}

class AppSettings {
  const AppSettings({
    this.currencyCode = 'INR',
    this.ratePerKm = 12.0,
    this.dailyMealAllowance = 600.0,
    this.defaultParkingRate = 0.0,
    this.monthlyBudgetLimit = 0.0,
    this.defaultTaxRatePercent = 0.0,
    this.autoRoundTrip = true,
    this.distanceUnit = DistanceUnit.km,
    this.employeeName = '',
    this.department = '',
    this.themeMode = ThemeMode.system,
  });

  final String currencyCode;
  final double ratePerKm;
  final double dailyMealAllowance;
  final double defaultParkingRate;
  final double monthlyBudgetLimit;
  final double defaultTaxRatePercent;
  final bool autoRoundTrip;
  final DistanceUnit distanceUnit;
  final String employeeName;
  final String department;
  final ThemeMode themeMode;

  CurrencyOption get currency => CurrencyOption.byCode(currencyCode);

  AppSettings copyWith({
    String? currencyCode,
    double? ratePerKm,
    double? dailyMealAllowance,
    double? defaultParkingRate,
    double? monthlyBudgetLimit,
    double? defaultTaxRatePercent,
    bool? autoRoundTrip,
    DistanceUnit? distanceUnit,
    String? employeeName,
    String? department,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      currencyCode: currencyCode ?? this.currencyCode,
      ratePerKm: ratePerKm ?? this.ratePerKm,
      dailyMealAllowance: dailyMealAllowance ?? this.dailyMealAllowance,
      defaultParkingRate: defaultParkingRate ?? this.defaultParkingRate,
      monthlyBudgetLimit: monthlyBudgetLimit ?? this.monthlyBudgetLimit,
      defaultTaxRatePercent:
          defaultTaxRatePercent ?? this.defaultTaxRatePercent,
      autoRoundTrip: autoRoundTrip ?? this.autoRoundTrip,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      employeeName: employeeName ?? this.employeeName,
      department: department ?? this.department,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => {
    'currencyCode': currencyCode,
    'ratePerKm': ratePerKm,
    'dailyMealAllowance': dailyMealAllowance,
    'defaultParkingRate': defaultParkingRate,
    'monthlyBudgetLimit': monthlyBudgetLimit,
    'defaultTaxRatePercent': defaultTaxRatePercent,
    'autoRoundTrip': autoRoundTrip,
    'distanceUnit': distanceUnit.name,
    'employeeName': employeeName,
    'department': department,
    'themeMode': themeMode.name,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      ratePerKm: (json['ratePerKm'] as num?)?.toDouble() ?? 12.0,
      dailyMealAllowance:
          (json['dailyMealAllowance'] as num?)?.toDouble() ?? 600.0,
      defaultParkingRate:
          (json['defaultParkingRate'] as num?)?.toDouble() ?? 0.0,
      monthlyBudgetLimit:
          (json['monthlyBudgetLimit'] as num?)?.toDouble() ?? 0.0,
      defaultTaxRatePercent:
          (json['defaultTaxRatePercent'] as num?)?.toDouble() ?? 0.0,
      autoRoundTrip: json['autoRoundTrip'] as bool? ?? true,
      distanceUnit: DistanceUnit.fromName(json['distanceUnit'] as String?),
      employeeName: json['employeeName'] as String? ?? '',
      department: json['department'] as String? ?? '',
      themeMode: themeMode,
    );
  }
}
