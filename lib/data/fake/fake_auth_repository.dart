import 'dart:async';

import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/models/app_user.dart';
import 'package:ahead/domain/repositories/auth_repository.dart';

/// In-memory fake [AuthRepository] for UI development and tests.
///
/// Fake accounts only. Passwords given to the constructor exist only in
/// memory for the test or demo and are never logged.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    Map<String, ({String password, AppUser user})> accounts = const {},
    AppUser? signedInAs,
    this.googleUser,
    Duration latency = Duration.zero,
  }) : _accounts = Map.of(accounts),
       _current = signedInAs,
       _store = FakeStore(latency: latency);

  final Map<String, ({String password, AppUser user})> _accounts;
  final FakeStore _store;
  final StreamController<AppUser?> _changes =
      StreamController<AppUser?>.broadcast();
  AppUser? _current;
  int _nextId = 1;

  /// The account "Continue with Google" signs into. Null simulates the user
  /// closing the Google sheet (cancelled).
  final AppUser? googleUser;

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _store.delay();
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      return const Err(DomainError(DomainErrorKind.invalidCredentials));
    }
    return Ok(_setCurrent(account.user));
  }

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    await _store.delay();
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      return const Err(DomainError(DomainErrorKind.emailAlreadyInUse));
    }
    final user = AppUser(id: 'fake-user-${_nextId++}', email: key, name: name);
    _accounts[key] = (password: password, user: user);
    return Ok(_setCurrent(user));
  }

  @override
  Future<Result<AppUser>> signInWithGoogle() async {
    await _store.delay();
    final user = googleUser;
    if (user == null) {
      return const Err(DomainError(DomainErrorKind.cancelled));
    }
    return Ok(_setCurrent(user));
  }

  @override
  Future<void> signOut() async {
    await _store.delay();
    _clearCurrent();
  }

  /// Fake-only: removes the signed-in account and signs out (used by the
  /// fake "delete all data", FR-17).
  Future<void> deleteCurrentAccount() async {
    final user = _current;
    if (user == null) return;
    _accounts.removeWhere((_, account) => account.user.id == user.id);
    _clearCurrent();
  }

  /// Fake-only: replaces the signed-in user's settings (FR-15).
  void updateCurrentSettings(UserSettings settings) {
    final user = _current;
    if (user == null) return;
    final updated = user.copyWith(settings: settings);
    final key = user.email.toLowerCase();
    final account = _accounts[key];
    if (account != null) {
      _accounts[key] = (password: account.password, user: updated);
    }
    _current = updated;
  }

  Future<void> dispose() async {
    await _changes.close();
    await _store.dispose();
  }

  AppUser _setCurrent(AppUser user) {
    _current = user;
    _changes.add(user);
    return user;
  }

  void _clearCurrent() {
    _current = null;
    _changes.add(null);
  }
}
