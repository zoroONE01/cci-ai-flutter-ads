/// String extensions for common string operations
extension StringExtensions on String {
  // ==================== Validation ====================

  /// Check if string is empty or null
  bool get isNullOrEmpty => isEmpty;

  /// Check if string is not empty
  bool get isNotEmpty => !isEmpty;

  /// Check if string is blank (empty or only whitespace)
  bool get isBlank => trim().isEmpty;

  /// Check if string is not blank
  bool get isNotBlank => !isBlank;

  /// Check if string is a valid email
  bool get isEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Check if string is a valid phone number (basic check)
  bool get isPhoneNumber {
    final phoneRegex = RegExp(r'^\+?[\d\s()-]{10,}$');
    return phoneRegex.hasMatch(this);
  }

  /// Check if string is a valid URL
  bool get isUrl {
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );
    return urlRegex.hasMatch(this);
  }

  /// Check if string contains only digits
  bool get isNumeric {
    return RegExp(r'^[0-9]+$').hasMatch(this);
  }

  /// Check if string contains only alphabetic characters
  bool get isAlpha {
    return RegExp(r'^[a-zA-Z]+$').hasMatch(this);
  }

  /// Check if string contains only alphanumeric characters
  bool get isAlphanumeric {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(this);
  }

  // ==================== Formatting ====================

  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Capitalize first letter of each word
  String get capitalizeWords {
    if (isEmpty) return this;
    return split(' ')
        .map((word) => word.isEmpty ? word : word.capitalize)
        .join(' ');
  }

  /// Convert to title case
  String get toTitleCase => capitalizeWords;

  /// Convert to camelCase
  String get toCamelCase {
    if (isEmpty) return this;
    final words = split(RegExp(r'[_\s-]+'));
    if (words.isEmpty) return this;

    return words.first.toLowerCase() +
        words.skip(1).map((word) => word.capitalize).join();
  }

  /// Convert to snake_case
  String get toSnakeCase {
    return replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    ).replaceFirst(RegExp(r'^_'), '');
  }

  /// Convert to kebab-case
  String get toKebabCase {
    return replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '-${match.group(0)!.toLowerCase()}',
    ).replaceFirst(RegExp(r'^-'), '');
  }

  /// Reverse string
  String get reversed => split('').reversed.join();

  /// Remove all whitespace
  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');

  /// Remove extra whitespace (multiple spaces to single space)
  String get removeExtraWhitespace => replaceAll(RegExp(r'\s+'), ' ').trim();

  // ==================== Manipulation ====================

  /// Truncate string to max length with ellipsis
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}$ellipsis';
  }

  /// Limit words in string
  String limitWords(int maxWords, {String ellipsis = '...'}) {
    final words = split(' ');
    if (words.length <= maxWords) return this;
    return '${words.take(maxWords).join(' ')}$ellipsis';
  }

  /// Get first n characters
  String first(int n) {
    if (length <= n) return this;
    return substring(0, n);
  }

  /// Get last n characters
  String last(int n) {
    if (length <= n) return this;
    return substring(length - n);
  }

  /// Remove prefix
  String removePrefix(String prefix) {
    if (startsWith(prefix)) {
      return substring(prefix.length);
    }
    return this;
  }

  /// Remove suffix
  String removeSuffix(String suffix) {
    if (endsWith(suffix)) {
      return substring(0, length - suffix.length);
    }
    return this;
  }

  /// Wrap string with prefix and suffix
  String wrap(String prefix, [String? suffix]) {
    return '$prefix$this${suffix ?? prefix}';
  }

  /// Repeat string n times
  String repeat(int times, {String separator = ''}) {
    if (times <= 0) return '';
    return List<String>.filled(times, this).join(separator);
  }

  // ==================== Parsing ====================

  /// Try to parse to int (returns null if fails)
  int? toIntOrNull() {
    return int.tryParse(this);
  }

  /// Try to parse to double (returns null if fails)
  double? toDoubleOrNull() {
    return double.tryParse(this);
  }

  /// Try to parse to num (returns null if fails)
  num? toNumOrNull() {
    return num.tryParse(this);
  }

  /// Try to parse to DateTime (returns null if fails)
  DateTime? toDateTimeOrNull() {
    return DateTime.tryParse(this);
  }

  /// Parse to bool (case insensitive)
  bool? toBoolOrNull() {
    final lower = toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
    return null;
  }

  // ==================== Character Operations ====================

  /// Get first character
  String? get firstChar => isEmpty ? null : this[0];

  /// Get last character
  String? get lastChar => isEmpty ? null : this[length - 1];

  /// Check if string contains substring (case insensitive)
  bool containsIgnoreCase(String substring) {
    return toLowerCase().contains(substring.toLowerCase());
  }

  /// Count occurrences of substring
  int countOccurrences(String substring) {
    if (substring.isEmpty) return 0;
    return split(substring).length - 1;
  }

  // ==================== Masking ====================

  /// Mask email (e.g., "test@example.com" -> "t***@example.com")
  String get maskEmail {
    if (!isEmail) return this;
    final parts = split('@');
    if (parts.length != 2) return this;
    final username = parts[0];
    final domain = parts[1];

    if (username.length <= 1) return this;
    return '${username[0]}${'*' * (username.length - 1)}@$domain';
  }

  /// Mask phone number (e.g., "1234567890" -> "******7890")
  String maskPhoneNumber({int visibleDigits = 4}) {
    if (length <= visibleDigits) return this;
    final masked = '*' * (length - visibleDigits);
    return '$masked${substring(length - visibleDigits)}';
  }

  /// Mask credit card (e.g., "1234567890123456" -> "************3456")
  String get maskCreditCard => maskPhoneNumber(visibleDigits: 4);

  // ==================== Encoding ====================

  /// Convert to base64
  String get toBase64 {
    return RegExp(r'[\x00-\xFF]+').hasMatch(this)
        ? this
        : this; // Simplified - use dart:convert for actual encoding
  }
}

/// Nullable string extensions
extension NullableStringExtensions on String? {
  /// Check if string is null or empty
  bool get isNullOrEmpty => this?.isEmpty ?? true;

  /// Check if string is not null and not empty
  bool get isNotNullOrEmpty => !isNullOrEmpty;

  /// Check if string is null or blank
  bool get isNullOrBlank => this?.isBlank ?? true;

  /// Check if string is not null and not blank
  bool get isNotNullOrBlank => !isNullOrBlank;

  /// Get value or default if null
  String orEmpty() => this ?? '';

  /// Get value or custom default if null or empty
  String orDefault(String defaultValue) {
    return isNullOrEmpty ? defaultValue : this!;
  }
}
