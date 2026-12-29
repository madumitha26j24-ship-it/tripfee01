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

  static String distance(double km) {
    final value = km % 1 == 0 ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
    return '$value km';
  }
}
