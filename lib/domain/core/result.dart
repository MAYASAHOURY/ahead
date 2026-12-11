import 'package:ahead/domain/core/domain_error.dart';

/// Outcome of a one-off command (sign in, connect Moodle, rate a summary…).
/// Commands never throw for expected failures. They return [Err] with a typed
/// [DomainError] so every error state is handled explicitly in the UI.
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Ok<$T>($value)';
}

final class Err<T> extends Result<T> {
  const Err(this.error);

  final DomainError error;

  @override
  bool operator ==(Object other) => other is Err<T> && other.error == error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'Err<$T>($error)';
}
