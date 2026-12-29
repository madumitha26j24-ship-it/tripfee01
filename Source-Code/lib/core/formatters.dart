import '../models/app_settings.dart';

class Formatters {
  const Formatters._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String currency(double amount, CurrencyOption option) {
    final negative = amount < 0;
    final absValue = amount.abs();
    final decimals = option.code == 'JPY' ? 0 : 2;
    final fixed = absValue.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? '.${parts[1]}' : '';

    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final posFromRight = intPart.length - i;
      buffer.write(intPart[i]);
      if (posFromRight > 1 && posFromRight % 3 == 1) {
        buffer.write(',');
      }
    }

    final sign = negative ? '-' : '';
    return '$sign${option.symbol}${buffer.toString()}$decPart';
  }

  static String compactDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _months[date.month - 1];
    return '$day $month ${date.year}';
  }

  static String distance(double km, [DistanceUnit unit = DistanceUnit.km]) {
    final converted = unit.fromKm(km);
    final value = converted % 1 == 0
        ? converted.toStringAsFixed(0)
        : converted.toStringAsFixed(1);
    return '$value ${unit.symbol}';
  }

  static String compactDateRange(DateTime start, DateTime? end) {
    if (end == null ||
        (start.year == end.year &&
            start.month == end.month &&
            start.day == end.day)) {
      return compactDate(start);
    }
    return '${compactDate(start)} – ${compactDate(end)}';
  }

  static String percent(double ratio) {
    final pct = (ratio * 100).clamp(0, 999);
    return '${pct.toStringAsFixed(pct % 1 == 0 ? 0 : 1)}%';
  }

  static String csvEscape(String value) {
    final escaped = value.replaceAll('"', '""');
    if (escaped.contains(',') ||
        escaped.contains('"') ||
        escaped.contains('\n') ||
        escaped.contains('\r')) {
      return '"$escaped"';
    }
    return escaped;
  }
}
