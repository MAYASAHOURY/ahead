import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/app_notification.dart';

/// The in-app notifications center (S-6, FR-14, FR-15, FR-16, US-5).
///
/// `AppNotification.targetId` says what a notification opens:
/// * `explanationReady`, `summaryReady`: a lecture id.
/// * `assignmentDue`, `moodleChange`: an assignment id.
///
/// The UI builds the title from `type` (l10n); `text` is a detail line from
/// the data. Types the student turned off in settings are not listed.
abstract interface class NotificationsRepository {
  /// The signed-in user's notifications, newest first. [Empty] when there
  /// are none.
  Stream<Snapshot<List<AppNotification>>> watchNotifications();

  /// How many listed notifications are unread; updates immediately.
  Stream<int> watchUnreadCount();

  /// Marks one notification as read. `notFound` when it isn't the user's.
  Future<Result<void>> markRead(String id);

  /// Marks every listed notification as read.
  Future<Result<void>> markAllRead();
}
