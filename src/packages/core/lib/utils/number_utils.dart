import 'package:intl/intl.dart';

/// Number formatting utilities
class NumberUtils {
  NumberUtils._();

  /// Format number with thousand separators
  static String format(
    num number, {
    int decimalDigits = 0,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: decimalDigits,
    );
    return formatter.format(number);
  }

  /// Format number as currency
  static String formatCurrency(
    num amount, {
    String symbol = '\$',
    int decimalDigits = 2,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Format number as percentage
  static String formatPercentage(
    num value, {
    int decimalDigits = 0,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.percentPattern(locale);
    formatter.minimumFractionDigits = decimalDigits;
    formatter.maximumFractionDigits = decimalDigits;
    return formatter.format(value);
  }

  /// Format file size (bytes) to readable format
  static String formatFileSize(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 B';

    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
    final i = (bytes.bitLength - 1) ~/ 10;
    final size = bytes / (1 << (i * 10));

    return '${size.toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  /// Abbreviate large numbers (e.g., 1000 -> 1K)
  static String abbreviate(num number, {int decimals = 1}) {
    if (number < 1000) return number.toString();

    const suffixes = ['', 'K', 'M', 'B', 'T'];
    int index = 0;
    double value = number.toDouble();

    while (value >= 1000 && index < suffixes.length - 1) {
      value /= 1000;
      index++;
    }

    return '${value.toStringAsFixed(decimals)}${suffixes[index]}';
  }

  /// Parse string to number
  static num? parse(String value) {
    return num.tryParse(value.replaceAll(RegExp(r'[^\d.-]'), ''));
  }

  /// Parse string to int
  static int? parseInt(String value) {
    return int.tryParse(value.replaceAll(RegExp(r'[^\d-]'), ''));
  }

  /// Parse string to double
  static double? parseDouble(String value) {
    return double.tryParse(value.replaceAll(RegExp(r'[^\d.-]'), ''));
  }

  /// Check if number is in range
  static bool inRange(num value, num min, num max) {
    return value >= min && value <= max;
  }

  /// Clamp number to range
  static num clamp(num value, num min, num max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  /// Round to specified decimal places
  static double roundToDecimals(double value, int decimals) {
    final mod = 10.0 * decimals;
    return (value * mod).round() / mod;
  }

  /// Convert number to roman numerals
  static String toRoman(int number) {
    if (number < 1 || number > 3999) {
      throw ArgumentError('Number must be between 1 and 3999');
    }

    const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
    const numerals = [
      'M',
      'CM',
      'D',
      'CD',
      'C',
      'XC',
      'L',
      'XL',
      'X',
      'IX',
      'V',
      'IV',
      'I'
    ];

    String result = '';
    int remaining = number;

    for (int i = 0; i < values.length; i++) {
      while (remaining >= values[i]) {
        result += numerals[i];
        remaining -= values[i];
      }
    }

    return result;
  }

  /// Generate random number in range
  static int random(int min, int max) {
    final random = DateTime.now().millisecondsSinceEpoch % (max - min + 1);
    return min + random;
  }

  /// Calculate percentage
  static double percentage(num value, num total) {
    if (total == 0) return 0;
    return (value / total) * 100;
  }

  /// Calculate percentage change
  static double percentageChange(num oldValue, num newValue) {
    if (oldValue == 0) return 0;
    return ((newValue - oldValue) / oldValue) * 100;
  }
}
