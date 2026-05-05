import 'package:intl/intl.dart';

/// Date time formatting utilities
class DateTimeUtils {
  DateTimeUtils._();

  // Common date formats
  static const String ddMMYYYY = 'dd/MM/yyyy';
  static const String yyyyMMdd = 'yyyy-MM-dd';
  static const String ddMMMYYYY = 'dd MMM yyyy';
  static const String hhmmss = 'HH:mm:ss';
  static const String hhmma = 'hh:mm a';
  static const String ddMMyyyyHHmmss = 'dd/MM/yyyy HH:mm:ss';
  static const String iso8601 = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";

  /// Format DateTime to string with specified format
  static String format(DateTime dateTime, {String format = ddMMYYYY}) {
    return DateFormat(format).format(dateTime);
  }

  /// Format DateTime to readable string (e.g., "Today", "Yesterday", "2 days ago")
  static String formatRelative(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
      }
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years year${years > 1 ? 's' : ''} ago';
    }
  }

  /// Parse string to DateTime
  static DateTime? parse(String dateString, {String? format}) {
    try {
      if (format != null) {
        return DateFormat(format).parse(dateString);
      }
      return DateTime.parse(dateString);
    } on Exception {
      return null;
    }
  }

  /// Check if date is today
  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  /// Check if date is yesterday
  static bool isYesterday(DateTime dateTime) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return dateTime.year == yesterday.year &&
        dateTime.month == yesterday.month &&
        dateTime.day == yesterday.day;
  }

  /// Check if date is tomorrow
  static bool isTomorrow(DateTime dateTime) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return dateTime.year == tomorrow.year &&
        dateTime.month == tomorrow.month &&
        dateTime.day == tomorrow.day;
  }

  /// Get start of day
  static DateTime startOfDay(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  /// Get end of day
  static DateTime endOfDay(DateTime dateTime) {
    return DateTime(
        dateTime.year, dateTime.month, dateTime.day, 23, 59, 59, 999);
  }

  /// Get difference in days between two dates
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return (to.difference(from).inHours / 24).round();
  }

  /// Convert DateTime to UTC
  static DateTime toUtc(DateTime dateTime) {
    return dateTime.toUtc();
  }

  /// Convert UTC to local time
  static DateTime toLocal(DateTime dateTime) {
    return dateTime.toLocal();
  }
}
