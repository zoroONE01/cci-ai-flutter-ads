/// DateTime extensions for common date operations
extension DateTimeExtensions on DateTime {
  // ==================== Formatting ====================

  /// Format as "yyyy-MM-dd"
  String get toDateString {
    return '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';
  }

  /// Format as "HH:mm:ss"
  String get toTimeString {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}:'
        '${second.toString().padLeft(2, '0')}';
  }

  /// Format as "yyyy-MM-dd HH:mm:ss"
  String get toDateTimeString {
    return '$toDateString $toTimeString';
  }

  /// Format as ISO 8601 string
  String get toIso8601 => toIso8601String();

  /// Format as Unix timestamp (seconds since epoch)
  int get toUnixTimestamp => millisecondsSinceEpoch ~/ 1000;

  /// Format as Unix timestamp in milliseconds
  int get toUnixTimestampMillis => millisecondsSinceEpoch;

  // ==================== Comparison ====================

  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Check if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Check if date is in the past
  bool get isPast => isBefore(DateTime.now());

  /// Check if date is in the future
  bool get isFuture => isAfter(DateTime.now());

  /// Check if date is in current week
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return isAfter(startOfWeek.copyWith(hour: 0, minute: 0, second: 0)) &&
        isBefore(endOfWeek.copyWith(hour: 23, minute: 59, second: 59));
  }

  /// Check if date is in current month
  bool get isThisMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }

  /// Check if date is in current year
  bool get isThisYear {
    return year == DateTime.now().year;
  }

  /// Check if year is leap year
  bool get isLeapYear {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  // ==================== Manipulation ====================

  /// Get start of day (00:00:00)
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// Get end of day (23:59:59.999)
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59, 999);
  }

  /// Get start of week (Monday)
  DateTime get startOfWeek {
    return subtract(Duration(days: weekday - 1)).startOfDay;
  }

  /// Get end of week (Sunday)
  DateTime get endOfWeek {
    return add(Duration(days: 7 - weekday)).endOfDay;
  }

  /// Get start of month
  DateTime get startOfMonth {
    return DateTime(year, month);
  }

  /// Get end of month
  DateTime get endOfMonth {
    return DateTime(year, month + 1, 0, 23, 59, 59, 999);
  }

  /// Get start of year
  DateTime get startOfYear {
    return DateTime(year);
  }

  /// Get end of year
  DateTime get endOfYear {
    return DateTime(year, 12, 31, 23, 59, 59, 999);
  }

  /// Add days
  DateTime addDays(int days) {
    return add(Duration(days: days));
  }

  /// Subtract days
  DateTime subtractDays(int days) {
    return subtract(Duration(days: days));
  }

  /// Add months
  DateTime addMonths(int months) {
    return DateTime(year, month + months, day, hour, minute, second);
  }

  /// Subtract months
  DateTime subtractMonths(int months) {
    return addMonths(-months);
  }

  /// Add years
  DateTime addYears(int years) {
    return DateTime(year + years, month, day, hour, minute, second);
  }

  /// Subtract years
  DateTime subtractYears(int years) {
    return addYears(-years);
  }

  /// Copy with new values
  DateTime copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
  }) {
    return DateTime(
      year ?? this.year,
      month ?? this.month,
      day ?? this.day,
      hour ?? this.hour,
      minute ?? this.minute,
      second ?? this.second,
      millisecond ?? this.millisecond,
      microsecond ?? this.microsecond,
    );
  }

  // ==================== Duration ====================

  /// Get difference from now
  Duration get fromNow {
    return DateTime.now().difference(this);
  }

  /// Get difference to now
  Duration get toNow {
    return difference(DateTime.now());
  }

  /// Get difference in days
  int differenceInDays(DateTime other) {
    return difference(other).inDays;
  }

  /// Get difference in hours
  int differenceInHours(DateTime other) {
    return difference(other).inHours;
  }

  /// Get difference in minutes
  int differenceInMinutes(DateTime other) {
    return difference(other).inMinutes;
  }

  // ==================== Properties ====================

  /// Get day of week (1 = Monday, 7 = Sunday)
  int get dayOfWeek => weekday;

  /// Get day of year (1-365/366)
  int get dayOfYear {
    return difference(DateTime(year)).inDays + 1;
  }

  /// Get week of year (1-53)
  int get weekOfYear {
    final firstDayOfYear = DateTime(year);
    final daysSinceFirstDay = difference(firstDayOfYear).inDays;
    return (daysSinceFirstDay / 7).ceil() + 1;
  }

  /// Get quarter (1-4)
  int get quarter {
    return ((month - 1) / 3).floor() + 1;
  }

  /// Get days in month
  int get daysInMonth {
    return DateTime(year, month + 1, 0).day;
  }

  /// Get month name
  String get monthName {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  /// Get short month name
  String get monthNameShort {
    return monthName.substring(0, 3);
  }

  /// Get weekday name
  String get weekdayName {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return weekdays[weekday - 1];
  }

  /// Get short weekday name
  String get weekdayNameShort {
    return weekdayName.substring(0, 3);
  }

  // ==================== Time Ago ====================

  /// Get relative time string (e.g., "2 hours ago", "3 days ago")
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inSeconds < 60) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    }
  }

  /// Get friendly date string (Today, Yesterday, or date)
  String get friendlyDate {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    if (isTomorrow) return 'Tomorrow';
    return toDateString;
  }
}

/// Nullable DateTime extensions
extension NullableDateTimeExtensions on DateTime? {
  /// Check if null or in the past
  bool get isNullOrPast => this?.isPast ?? true;

  /// Check if null or in the future
  bool get isNullOrFuture => this?.isFuture ?? true;

  /// Get value or current time if null
  DateTime orNow() => this ?? DateTime.now();
}
