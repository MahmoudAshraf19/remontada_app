/// Reusable input validation helpers.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\-\+]+@([\w\-]+\.)+[\w\-]{2,}$',
  );
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{8,15}$');

  static bool isValidEmail(String? value) {
    if (value == null) return false;
    return _emailRegex.hasMatch(value.trim());
  }

  static bool isValidPhone(String? value) {
    if (value == null) return false;
    return _phoneRegex.hasMatch(value.replaceAll(RegExp(r'\s+'), ''));
  }

  static bool isNonEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  static bool hasMinLength(String? value, int minLength) {
    if (value == null) return false;
    return value.trim().length >= minLength;
  }
}
