import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/auth_strings.dart';

/// Hebrew message for an auth failure. Never includes internal details, and
/// sign-in never reveals whether the email or the password was wrong.
String authErrorText(DomainErrorKind kind) => switch (kind) {
  DomainErrorKind.invalidCredentials => AuthStrings.errorInvalidCredentials,
  DomainErrorKind.emailAlreadyInUse => AuthStrings.errorEmailInUse,
  DomainErrorKind.network => AuthStrings.errorNetwork,
  DomainErrorKind.serviceUnavailable => AuthStrings.errorUnavailable,
  _ => AuthStrings.errorUnknown,
};
