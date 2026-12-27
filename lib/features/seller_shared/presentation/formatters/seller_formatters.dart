abstract final class SellerFormatters {
  static const List<String> _months = <String>[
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

  static String number(num value) {
    final String digits = value.round().abs().toString();
    final StringBuffer result = StringBuffer();
    for (int index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        result.write(',');
      }
      result.write(digits[index]);
    }
    return value < 0 ? '-$result' : result.toString();
  }

  static String currency(num value) => 'PKR ${number(value)}';

  static String compactCurrency(double value) {
    if (value >= 1000000) {
      return 'PKR ${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      return 'PKR ${(value / 1000).toStringAsFixed(0)}K';
    }
    return currency(value);
  }

  static String percentage(double ratio) => '${(ratio * 100).round()}%';

  static String date(DateTime value) =>
      '${value.day} ${_months[value.month - 1]} ${value.year}';

  static String month(DateTime value) => _months[value.month - 1];

  static String duration(int months) {
    if (months % 12 == 0) {
      final int years = months ~/ 12;
      return years == 1 ? '1 year' : '$years years';
    }
    return months == 1 ? '1 month' : '$months months';
  }
}
