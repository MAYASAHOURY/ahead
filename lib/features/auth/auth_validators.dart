import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// Client-side checks before any request (PRD M1 §6). Each returns the
/// localized message to show (Hebrew by default), or null when valid.
abstract final class AuthValidators {
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _letter = RegExp(r'[A-Za-z֐-׿]');
  static final RegExp _digit = RegExp(r'[0-9]');

  static const int minPasswordLength = 8;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;

  static String? name(AppLocalizations l10n, String? value) {
    final length = (value ?? '').trim().length;
    return length < minNameLength || length > maxNameLength
        ? l10n.auth_nameInvalid
        : null;
  }

  static String? email(AppLocalizations l10n, String? value) =>
      _email.hasMatch((value ?? '').trim()) ? null : l10n.auth_emailInvalid;

  /// Password strength for a new account.
  static String? newPassword(AppLocalizations l10n, String? value) {
    final password = value ?? '';
    final strong =
        password.length >= minPasswordLength &&
        _letter.hasMatch(password) &&
        _digit.hasMatch(password);
    return strong ? null : l10n.auth_passwordWeak;
  }

  /// Sign-in only checks that something was typed, so the policy is not
  /// revealed to someone guessing.
  static String? existingPassword(AppLocalizations l10n, String? value) =>
      (value ?? '').isEmpty ? l10n.auth_passwordRequired : null;

  static String? confirmPassword(
    AppLocalizations l10n,
    String? value,
    String password,
  ) => value == password ? null : l10n.auth_passwordsDontMatch;

  /// Emails are compared case-insensitively and without surrounding spaces.
  static String normalizeEmail(String value) => value.trim().toLowerCase();
}
