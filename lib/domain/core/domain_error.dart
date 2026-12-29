/// Kinds of failure the UI must handle. Hebrew messages belong to the UI
/// (l10n), never to the domain, and errors never carry internal details,
/// stack traces or secrets.
enum DomainErrorKind {
  /// No connection or the request timed out.
  network,

  /// Wrong email or password (FR-1).
  invalidCredentials,

  /// Sign-up with an email that already has an account (FR-1).
  emailAlreadyInUse,

  /// The pasted Moodle token is wrong or expired (US-1: "הטוקן לא תקין").
  invalidMoodleToken,

  /// The signed-in user may not access this resource (NFR-5).
  permissionDenied,

  /// The requested item doesn't exist (or isn't visible to this user).
  notFound,

  /// An external service (Moodle, AI, calendar) is unavailable (NFR-10).
  serviceUnavailable,

  /// The request itself is invalid: a slide outside the lecture, an answer
  /// option that doesn't exist, or retrying something that didn't fail.
  invalidInput,

  /// "Undo" came after its window closed (FR-9: 10 seconds).
  undoExpired,

  /// The user cancelled the flow (e.g. closed the Google sign-in sheet).
  cancelled,

  /// Anything else. Logged server-side without personal data.
  unknown,
}

/// A typed, safe-to-show domain error.
final class DomainError {
  const DomainError(this.kind, {this.retryAfter});

  final DomainErrorKind kind;

  /// When it makes sense to retry (e.g. AI unavailable: every 30 minutes,
  /// PRD §9 process diagram).
  final Duration? retryAfter;

  @override
  bool operator ==(Object other) =>
      other is DomainError &&
      other.kind == kind &&
      other.retryAfter == retryAfter;

  @override
  int get hashCode => Object.hash(kind, retryAfter);

  @override
  String toString() =>
      'DomainError(${kind.name}'
      '${retryAfter == null ? '' : ', retryAfter: $retryAfter'})';
}
