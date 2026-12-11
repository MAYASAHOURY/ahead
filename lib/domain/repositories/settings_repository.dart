import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/app_user.dart';

/// Settings & privacy for the signed-in student (FR-15, FR-17, US-7, S-10).
abstract interface class SettingsRepository {
  /// The notification switches (FR-15). [Failed] with `permissionDenied`
  /// when nobody is signed in.
  Stream<Snapshot<UserSettings>> watchSettings();

  /// Saves the notification switches. Errors: permissionDenied, network.
  Future<Result<void>> updateSettings(UserSettings settings);

  /// FR-17 / US-7: disconnects every system and deletes the account and all
  /// its data from the device and the server, then signs out (back to S-1).
  /// The UI must ask the student to type "מחק" before calling this.
  ///
  /// Errors: `network` when offline. The real implementation then queues the
  /// deletion and completes it when the connection returns (US-7 error).
  Future<Result<void>> deleteAllData();
}
