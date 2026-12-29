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

class AppSettings {
  const AppSettings({
    this.currencyCode = 'INR',
    this.ratePerKm = 12.0,
    this.dailyMealAllowance = 600.0,
    this.themeMode = ThemeMode.system,
  });

  final String currencyCode;
  final double ratePerKm;
  final double dailyMealAllowance;
  final ThemeMode themeMode;

  CurrencyOption get currency => CurrencyOption.byCode(currencyCode);

  AppSettings copyWith({
    String? currencyCode,
    double? ratePerKm,
    double? dailyMealAllowance,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      currencyCode: currencyCode ?? this.currencyCode,
      ratePerKm: ratePerKm ?? this.ratePerKm,
      dailyMealAllowance: dailyMealAllowance ?? this.dailyMealAllowance,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => {
    'currencyCode': currencyCode,
    'ratePerKm': ratePerKm,
    'dailyMealAllowance': dailyMealAllowance,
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
      dailyMealAllowance: (json['dailyMealAllowance'] as num?)?.toDouble() ?? 600.0,
      themeMode: themeMode,
    );
  }
}
