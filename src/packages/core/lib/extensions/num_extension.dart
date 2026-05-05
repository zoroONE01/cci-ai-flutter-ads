/// Number (int, double, num) extensions
extension NumExtensions on num {
  // ==================== Formatting ====================

  /// Format as currency (e.g., 1234.56 -> "$1,234.56")
  String toCurrency({
    String symbol = r'$',
    int decimalPlaces = 2,
    String thousandSeparator = ',',
    String decimalSeparator = '.',
  }) {
    final parts = toStringAsFixed(decimalPlaces).split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';

    // Add thousand separators
    final buffer = StringBuffer();
    var count = 0;
    for (var i = integerPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(thousandSeparator);
      }
      buffer.write(integerPart[i]);
      count++;
    }

    final formattedInteger = buffer.toString().split('').reversed.join();
    final formattedDecimal =
        decimalPart.isNotEmpty ? '$decimalSeparator$decimalPart' : '';

    return '$symbol$formattedInteger$formattedDecimal';
  }

  /// Format with thousand separators (e.g., 1234567 -> "1,234,567")
  String toFormattedString({String separator = ','}) {
    final integerPart = truncate().toString();
    final buffer = StringBuffer();
    var count = 0;

    for (var i = integerPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(separator);
      }
      buffer.write(integerPart[i]);
      count++;
    }

    return buffer.toString().split('').reversed.join();
  }

  /// Format as percentage (e.g., 0.25 -> "25%")
  String toPercentage({int decimalPlaces = 0}) {
    return '${(this * 100).toStringAsFixed(decimalPlaces)}%';
  }

  /// Format file size (bytes to human readable)
  String toFileSize({int decimals = 2}) {
    if (this < 0) return 'Invalid';
    if (this < 1024) return '${toStringAsFixed(decimals)} B';
    if (this < 1024 * 1024) {
      return '${(this / 1024).toStringAsFixed(decimals)} KB';
    }
    if (this < 1024 * 1024 * 1024) {
      return '${(this / (1024 * 1024)).toStringAsFixed(decimals)} MB';
    }
    return '${(this / (1024 * 1024 * 1024)).toStringAsFixed(decimals)} GB';
  }

  /// Compact number format (e.g., 1500 -> "1.5K", 1000000 -> "1M")
  String toCompact({int decimals = 1}) {
    if (abs() < 1000) return toStringAsFixed(decimals);
    if (abs() < 1000000) {
      return '${(this / 1000).toStringAsFixed(decimals)}K';
    }
    if (abs() < 1000000000) {
      return '${(this / 1000000).toStringAsFixed(decimals)}M';
    }
    return '${(this / 1000000000).toStringAsFixed(decimals)}B';
  }

  // ==================== Validation ====================

  /// Check if number is positive
  bool get isPositive => this > 0;

  /// Check if number is negative
  bool get isNegative => this < 0;

  /// Check if number is zero
  bool get isZero => this == 0;

  /// Check if number is even
  bool get isEven => this % 2 == 0;

  /// Check if number is odd
  bool get isOdd => !isEven;

  /// Check if number is in range (inclusive)
  bool inRange(num min, num max) {
    return this >= min && this <= max;
  }

  /// Check if number is between (exclusive)
  bool between(num min, num max) {
    return this > min && this < max;
  }

  // ==================== Mathematical Operations ====================

  /// Clamp value between min and max
  num clampValue(num min, num max) {
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }

  /// Get absolute value
  num get absolute => abs();

  /// Round to n decimal places
  double roundToDecimal(int places) {
    final mod = 10.0 * places;
    return ((this * mod).round() / mod);
  }

  /// Convert to percentage of total
  double percentageOf(num total) {
    if (total == 0) return 0;
    return (this / total) * 100;
  }

  /// Calculate percentage
  num percentOf(num percent) {
    return (this * percent) / 100;
  }

  // ==================== Conversion ====================

  /// Convert degrees to radians
  double get toRadians => this * (3.141592653589793 / 180.0);

  /// Convert radians to degrees
  double get toDegrees => this * (180.0 / 3.141592653589793);

  /// Convert to Duration (milliseconds)
  Duration get milliseconds => Duration(milliseconds: toInt());

  /// Convert to Duration (seconds)
  Duration get seconds => Duration(seconds: toInt());

  /// Convert to Duration (minutes)
  Duration get minutes => Duration(minutes: toInt());

  /// Convert to Duration (hours)
  Duration get hours => Duration(hours: toInt());

  /// Convert to Duration (days)
  Duration get days => Duration(days: toInt());
}

/// Integer specific extensions
extension IntExtensions on int {
  /// Check if prime number
  bool get isPrime {
    if (this <= 1) return false;
    if (this == 2) return true;
    if (isEven) return false;

    for (var i = 3; i * i <= this; i += 2) {
      if (this % i == 0) return false;
    }
    return true;
  }

  /// Get factorial
  int get factorial {
    if (this < 0) throw ArgumentError('Factorial of negative number');
    if (this == 0 || this == 1) return 1;

    var result = 1;
    for (var i = 2; i <= this; i++) {
      result *= i;
    }
    return result;
  }

  /// Convert to ordinal string (1 -> "1st", 2 -> "2nd", etc.)
  String get toOrdinal {
    if (this % 100 >= 11 && this % 100 <= 13) {
      return '${this}th';
    }

    switch (this % 10) {
      case 1:
        return '${this}st';
      case 2:
        return '${this}nd';
      case 3:
        return '${this}rd';
      default:
        return '${this}th';
    }
  }

  /// Convert to roman numeral
  String get toRoman {
    if (this <= 0 || this >= 4000) {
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
      'I',
    ];

    var result = '';
    var num = this;

    for (var i = 0; i < values.length; i++) {
      while (num >= values[i]) {
        result += numerals[i];
        num -= values[i];
      }
    }

    return result;
  }

  /// Repeat action n times
  void times(void Function(int index) action) {
    for (var i = 0; i < this; i++) {
      action(i);
    }
  }

  /// Create list from 0 to this-1
  List<int> get range => List.generate(this, (i) => i);

  /// Create list from start to this
  List<int> rangeTo(int end) {
    if (this > end) return [];
    return List.generate(end - this + 1, (i) => this + i);
  }
}

/// Double specific extensions
extension DoubleExtensions on double {
  /// Round to nearest 0.5
  double get roundToHalf {
    return (this * 2).round() / 2;
  }

  /// Round to nearest quarter
  double get roundToQuarter {
    return (this * 4).round() / 4;
  }

  /// Check if almost equal (within epsilon)
  bool almostEqual(double other, {double epsilon = 0.0001}) {
    return (this - other).abs() < epsilon;
  }
}

/// Nullable num extensions
extension NullableNumExtensions on num? {
  /// Get value or zero if null
  num orZero() => this ?? 0;

  /// Get value or default if null
  num orDefault(num defaultValue) => this ?? defaultValue;

  /// Check if null or zero
  bool get isNullOrZero => this == null || this == 0;

  /// Check if null or negative
  bool get isNullOrNegative => this == null || this! < 0;

  /// Check if null or positive
  bool get isNullOrPositive => this == null || this! > 0;
}
