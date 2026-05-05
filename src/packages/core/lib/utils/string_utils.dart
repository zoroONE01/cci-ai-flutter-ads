/// String utilities and extensions
class StringUtils {
  StringUtils._();

  /// Check if string is null or empty
  static bool isNullOrEmpty(String? value) {
    return value == null || value.isEmpty;
  }

  /// Check if string is null, empty, or only whitespace
  static bool isNullOrWhitespace(String? value) {
    return value == null || value.trim().isEmpty;
  }

  /// Capitalize first letter
  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  /// Capitalize first letter of each word
  static String capitalizeWords(String value) {
    if (value.isEmpty) return value;
    return value.split(' ').map((word) => capitalize(word)).join(' ');
  }

  /// Convert to title case
  static String toTitleCase(String value) {
    return capitalizeWords(value.toLowerCase());
  }

  /// Truncate string to specified length with ellipsis
  static String truncate(String value, int maxLength,
      {String ellipsis = '...'}) {
    if (value.length <= maxLength) return value;
    return '${value.substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  /// Remove all whitespace
  static String removeWhitespace(String value) {
    return value.replaceAll(RegExp(r'\s+'), '');
  }

  /// Check if string contains only letters
  static bool isAlpha(String value) {
    return RegExp(r'^[a-zA-Z]+$').hasMatch(value);
  }

  /// Check if string contains only numbers
  static bool isNumeric(String value) {
    return RegExp(r'^[0-9]+$').hasMatch(value);
  }

  /// Check if string contains only alphanumeric characters
  static bool isAlphanumeric(String value) {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value);
  }

  /// Check if string is a valid email
  static bool isEmail(String value) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(value);
  }

  /// Check if string is a valid URL
  static bool isUrl(String value) {
    return RegExp(
      r'^(http|https):\/\/[^\s$.?#].[^\s]*$',
    ).hasMatch(value);
  }

  /// Check if string is a valid phone number (basic check)
  static bool isPhoneNumber(String value) {
    return RegExp(r'^[0-9+\-\s()]+$').hasMatch(value) && value.length >= 10;
  }

  /// Mask string (e.g., for credit card numbers)
  static String mask(
    String value, {
    int visibleStart = 0,
    int visibleEnd = 4,
    String maskChar = '*',
  }) {
    if (value.length <= visibleStart + visibleEnd) return value;

    final start = value.substring(0, visibleStart);
    final end = value.substring(value.length - visibleEnd);
    final masked = maskChar * (value.length - visibleStart - visibleEnd);

    return '$start$masked$end';
  }

  /// Convert string to snake_case
  static String toSnakeCase(String value) {
    return value
        .replaceAllMapped(
          RegExp(r'[A-Z]'),
          (match) => '_${match.group(0)!.toLowerCase()}',
        )
        .replaceAll(RegExp(r'^_'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
  }

  /// Convert string to camelCase
  static String toCamelCase(String value) {
    final words = value.split(RegExp(r'[\s_-]+'));
    if (words.isEmpty) return value;

    final first = words.first.toLowerCase();
    final rest = words.skip(1).map((word) => capitalize(word));

    return first + rest.join();
  }

  /// Convert string to PascalCase
  static String toPascalCase(String value) {
    return value
        .split(RegExp(r'[\s_-]+'))
        .map((word) => capitalize(word))
        .join();
  }

  /// Remove diacritics (accents) from string
  static String removeDiacritics(String value) {
    const withDia =
        'ÀÁÂÃÄÅàáâãäåÒÓÔÕÕÖØòóôõöøÈÉÊËèéêëðÇçÐÌÍÎÏìíîïÙÚÛÜùúûüÑñŠšŸÿýŽž';
    const withoutDia =
        'AAAAAAaaaaaaOOOOOOOooooooEEEEeeeeeCcDIIIIiiiiUUUUuuuuNnSsYyyZz';

    String result = value;
    for (int i = 0; i < withDia.length; i++) {
      result = result.replaceAll(withDia[i], withoutDia[i]);
    }
    return result;
  }

  /// Reverse string
  static String reverse(String value) {
    return value.split('').reversed.join();
  }

  /// Count occurrences of substring
  static int countOccurrences(String value, String substring) {
    return substring.allMatches(value).length;
  }

  /// Generate random string
  static String randomString({
    int length = 10,
    bool includeNumbers = true,
    bool includeUppercase = true,
    bool includeLowercase = true,
    bool includeSpecialChars = false,
  }) {
    String chars = '';
    if (includeLowercase) chars += 'abcdefghijklmnopqrstuvwxyz';
    if (includeUppercase) chars += 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    if (includeNumbers) chars += '0123456789';
    if (includeSpecialChars) chars += '!@#\$%^&*()_+-=[]{}|;:,.<>?';

    if (chars.isEmpty) return '';

    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(
      length,
      (index) => chars[(random + index) % chars.length],
    ).join();
  }
}
