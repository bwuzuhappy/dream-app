/// Lightweight validation helpers used across skills, projects and portfolio.
///
/// Validation in this app is deliberately lenient: URLs may be empty (no
/// requirement to have one), and progress must fall within 0–100. No HTTPS
/// requirement is enforced and validation must never crash.
class Validation {
  Validation._();

  static final RegExp _urlPattern = RegExp(
    r'^(https?|ftp)://[^\s/$.?#].[^\s]*$',
    caseSensitive: false,
  );

  /// Valid URL format check. An empty or null input is NOT an error (URLs are
  /// optional everywhere); this only reports whether a *provided* value looks
  /// like a valid URL.
  static bool isValidUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return true;
    return _urlPattern.hasMatch(trimmed);
  }

  /// Normalizes a URL input: trims whitespace and returns null-equivalent
  /// empty string handling. Never throws.
  static String normalizeUrl(String? value) {
    return (value?.trim() ?? '').replaceFirst(RegExp(r'\/+$'), '');
  }

  /// Valid progress value (0–100). Lenient: clamps rather than throwing.
  static int normalizeProgress(num? value) {
    if (value == null) return 0;
    return value.round().clamp(0, 100);
  }
}
