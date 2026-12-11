import 'package:ahead/domain/domain.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// Localized message for an auth failure. Never includes internal details, and
/// sign-in never reveals whether the email or the password was wrong.
String authErrorText(AppLocalizations l10n, DomainErrorKind kind) =>
    switch (kind) {
      DomainErrorKind.invalidCredentials => l10n.auth_errorInvalidCredentials,
      DomainErrorKind.emailAlreadyInUse => l10n.auth_errorEmailInUse,
      DomainErrorKind.network => l10n.auth_errorNetwork,
      DomainErrorKind.serviceUnavailable => l10n.auth_errorUnavailable,
      _ => l10n.auth_errorUnknown,
    };
