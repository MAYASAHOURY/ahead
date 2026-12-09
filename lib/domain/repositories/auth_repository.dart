import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/models/app_user.dart';

/// Sign-up, sign-in and sign-out (FR-1, S-1).
///
/// Implementations: `FakeAuthRepository` (lib/data/fake) now; Firebase Auth in
/// Maya's Week 3 feature. Passwords are passed straight to the auth provider
/// and are never stored, logged or kept in memory longer than the call.
abstract interface class AuthRepository {
  /// Emits the signed-in user, or null when signed out. Emits the current
  /// state immediately on listen.
  Stream<AppUser?> authStateChanges();

  /// The signed-in user right now, or null.
  AppUser? get currentUser;

  /// Errors: invalidCredentials, network.
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Errors: emailAlreadyInUse, network.
  Future<Result<AppUser>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  /// Opens the native / system-browser Google flow, never a WebView.
  /// Errors: cancelled, network.
  Future<Result<AppUser>> signInWithGoogle();

  /// Signs out and clears this user's on-device data and secure storage.
  Future<void> signOut();
}
