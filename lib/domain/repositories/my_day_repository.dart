import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/my_day.dart';

/// Data for the S-2 "היום שלי" screen (FR-4, FR-5, US-2).
///
/// State contract for [watchMyDay]:
/// * [Loading] first, while nothing is cached.
/// * [Ready] with `sync.isOffline == false`: fresh data.
/// * [Ready] with `sync.isOffline == true`: cached data, so show "אין חיבור ·
///   עודכן לאחרונה ב-HH:MM" (US-2 error case, NFR-13).
/// * [Ready] whose `MyDay.isEmptyDay` is true: show "אין היום הרצאות. המטלה
///   הבאה: …" (US-2 edge case), never an empty screen.
/// * [Failed]: no connection and nothing cached.
/// * **Never [Empty]** (v0.2): an empty day is [Ready] with
///   `MyDay.isEmptyDay == true`, so the UI can still show the next assignment.
abstract interface class MyDayRepository {
  /// Emits the current state immediately on listen, then every change
  /// (hourly sync, pull-to-refresh, notification read, …).
  Stream<Snapshot<MyDay>> watchMyDay();

  /// Pull-to-refresh (FR-5). Errors: network, serviceUnavailable. On error the
  /// stream keeps the cached data and marks it offline.
  Future<Result<void>> refresh();
}
