import 'package:ahead/domain/domain.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// Localized message for an auth failure. Never includes internal details, and
/// sign-in never reveals whether the email or the password was wrong.
String authErrorText(AppLocalizations l10n, DomainErrorKind kind) =>
    switch (kind) {
      DomainErrorKind.invalidCredentials => l10n.authErrorInvalidCredentials,
      DomainErrorKind.emailAlreadyInUse => l10n.authErrorEmailInUse,
      DomainErrorKind.network => l10n.authErrorNetwork,
      DomainErrorKind.serviceUnavailable => l10n.authErrorUnavailable,
      _ => l10n.authErrorUnknown,
    };
