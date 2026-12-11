import 'package:ahead/features/auth/auth_strings.dart';

/// Client-side checks before any request (PRD M1 §6). Each returns the
/// Hebrew message to show, or null when the value is valid.
abstract final class AuthValidators {
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _letter = RegExp(r'[A-Za-z֐-׿]');
  static final RegExp _digit = RegExp(r'[0-9]');

  static const int minPasswordLength = 8;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;

  static String? name(String? value) {
    final length = (value ?? '').trim().length;
    return length < minNameLength || length > maxNameLength
        ? AuthStrings.nameInvalid
        : null;
  }

  static String? email(String? value) =>
      _email.hasMatch((value ?? '').trim()) ? null : AuthStrings.emailInvalid;

  /// Password strength for a new account.
  static String? newPassword(String? value) {
    final password = value ?? '';
    final strong =
        password.length >= minPasswordLength &&
        _letter.hasMatch(password) &&
        _digit.hasMatch(password);
    return strong ? null : AuthStrings.passwordWeak;
  }

  /// Sign-in only checks that something was typed, so the policy is not
  /// revealed to someone guessing.
  static String? existingPassword(String? value) =>
      (value ?? '').isEmpty ? AuthStrings.passwordRequired : null;

  static String? confirmPassword(String? value, String password) =>
      value == password ? null : AuthStrings.passwordsDontMatch;

  /// Emails are compared case-insensitively and without surrounding spaces.
  static String normalizeEmail(String value) => value.trim().toLowerCase();
}
