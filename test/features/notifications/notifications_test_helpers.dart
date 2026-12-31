import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/notifications/notifications_screen.dart';
import 'package:ahead/features/notifications/notifications_sections.dart'
    show notificationDetail;

import '../../helpers/pump_he.dart';

final AppLocalizations he = lookupAppLocalizations(const Locale('he'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// Monday 14.12.2026, 12:00.
final DateTime kNow = DateTime(2026, 12, 14, 12);
final SyncInfo sync = SyncInfo(lastUpdated: kNow);

AppNotification notification(
  String id,
  NotificationType type, {
  required DateTime at,
  String text = '',
  bool read = false,
  String? target,
}) => AppNotification(
  id: id,
  userId: 'u-noa',
  type: type,
  text: text,
  read: read,
  createdAt: at,
  targetId: target,
);

/// One of each type, out of order, as Maya's logic sends them (#52):
/// the detail line is data only.
/// - a moved deadline, 4.5 hours ago, unread;
/// - a summary, 5 minutes ago, unread;
/// - a reminder, yesterday at 18:00, unread;
/// - an explanation, a week ago (7.12, 10:18), read.
final AppNotification moved = notification(
  'n-moved',
  NotificationType.moodleChange,
  at: DateTime(2026, 12, 14, 7, 30),
  text: 'מטלה 2 · מבני נתונים · 12.12 ← 15.12',
  target: 'assignment-2',
);
final AppNotification summary = notification(
  'n-summary',
  NotificationType.summaryReady,
  at: DateTime(2026, 12, 14, 11, 55),
  text: 'מבני נתונים · הרצאה 7',
  target: 'lecture-ds-7',
);
final AppNotification reminder = notification(
  'n-reminder',
  NotificationType.assignmentDue,
  at: DateTime(2026, 12, 13, 18),
  text: 'מטלה 3 · מערכות הפעלה',
  target: 'assignment-3',
);
final AppNotification explanation = notification(
  'n-explanation',
  NotificationType.explanationReady,
  at: DateTime(2026, 12, 7, 10, 18),
  text: 'מבני נתונים · הרצאה 5',
  read: true,
  target: 'lecture-ds-5',
);
final List<AppNotification> all = [explanation, reminder, moved, summary];

/// Test-only [NotificationsRepository] (lib/data/fake is Maya's). It follows
/// contract v0.3: newest first, [Empty] when there are none, `markRead` →
/// `notFound` for an id that isn't listed. A test can give fixed snapshots,
/// make a call fail, hold calls in flight ([gate]) or add notifications
/// ([add]).
class StubNotifications implements NotificationsRepository {
  StubNotifications({
    List<AppNotification> items = const [],
    this.snapshots = const [],
    this.offline = false,
    this.markReadError,
    this.markAllError,
  }) : _items = [...items];

  /// Fixed snapshots, one per `watchNotifications` call; once they run out
  /// the stream shows the stub's items, live.
  final List<Snapshot<List<AppNotification>>> snapshots;

  bool offline;
  DomainError? markReadError;
  DomainError? markAllError;

  /// Holds `markRead` and `markAllRead` until completed.
  Completer<void>? gate;

  final List<AppNotification> _items;
  final _changes = StreamController<void>.broadcast();

  var watches = 0;
  final reads = <String>[];
  var markAlls = 0;

  List<AppNotification> get items => List.unmodifiable(_items);

  int get unread => _items.where((n) => !n.read).length;

  /// A new notification arrives.
  void add(AppNotification notification) {
    _items.add(notification);
    _changes.add(null);
  }

  void dispose() => unawaited(_changes.close());

  Snapshot<List<AppNotification>> _read() {
    final s = SyncInfo(lastUpdated: kNow, isOffline: offline);
    if (_items.isEmpty) return Empty(sync: s);
    return Ready(
      [..._items]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      sync: s,
    );
  }

  Stream<Snapshot<List<AppNotification>>> _live() {
    StreamSubscription<void>? changes;
    late final StreamController<Snapshot<List<AppNotification>>> out;
    out = StreamController<Snapshot<List<AppNotification>>>(
      onListen: () {
        out.add(_read());
        changes = _changes.stream.listen((_) => out.add(_read()));
      },
      onCancel: () async {
        await changes?.cancel();
        await out.close();
      },
    );
    return out.stream;
  }

  @override
  Stream<Snapshot<List<AppNotification>>> watchNotifications() {
    final index = watches++;
    if (index < snapshots.length) return Stream.value(snapshots[index]);
    return _live();
  }

  @override
  Stream<int> watchUnreadCount() => _live()
      .map(
        (s) => switch (s) {
          Ready(:final data) => data.where((n) => !n.read).length,
          _ => 0,
        },
      )
      .distinct();

  AppNotification _readCopy(AppNotification n) => AppNotification(
    id: n.id,
    userId: n.userId,
    type: n.type,
    text: n.text,
    read: true,
    createdAt: n.createdAt,
    targetId: n.targetId,
  );

  @override
  Future<Result<void>> markRead(String id) async {
    reads.add(id);
    await gate?.future;
    final error = markReadError;
    if (error != null) return Err(error);
    final i = _items.indexWhere((n) => n.id == id);
    if (i < 0) return const Err(DomainError(DomainErrorKind.notFound));
    _items[i] = _readCopy(_items[i]);
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> markAllRead() async {
    markAlls++;
    await gate?.future;
    final error = markAllError;
    if (error != null) return Err(error);
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _readCopy(_items[i]);
    }
    _changes.add(null);
    return const Ok(null);
  }
}

/// What the screen asked to open.
class Opened {
  final practice = <String>[];
  final summaries = <String>[];
  var assignments = 0;
}

/// Pumps S-6 in Hebrew (RTL) on a phone-sized view, and lets the stream
/// arrive (no time passes). [clock] defaults to [kNow].
Future<Opened> pumpNotifications(
  WidgetTester tester,
  StubNotifications repository, {
  DateTime Function()? clock,
  Size size = kPhoneSize,
  Locale locale = const Locale('he'),
}) async {
  usePhoneView(tester, size: size);
  addTearDown(repository.dispose);
  final opened = Opened();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: NotificationsScreen(
        repository: repository,
        clock: clock ?? () => kNow,
        onOpenPractice: opened.practice.add,
        onOpenSummary: opened.summaries.add,
        onOpenAssignments: () => opened.assignments++,
      ),
    ),
  );
  await settle(tester);
  return opened;
}

/// Lets streams and calls answer: a few frames, no time passing.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
  }
}

/// The tile of the notification [id].
Finder tile(String id) => find.byKey(ValueKey('notifications.item.$id'));

/// [finder] inside the tile of [id].
Finder inTile(String id, Finder finder) =>
    find.descendant(of: tile(id), matching: finder);

/// The unread dot of the tile of [id].
Finder dotOf(String id) =>
    inTile(id, find.byKey(const ValueKey('notifications.unread-dot')));

const markAllKey = ValueKey('notifications.mark-all-read');
const bannerKey = ValueKey('notifications.permission-banner');

/// Scrolls [finder] into view and taps it, then lets the call answer.
Future<void> tapInList(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// Text inside the snackbar.
Finder inSnackBar(String text) =>
    find.descendant(of: find.byType(SnackBar), matching: find.text(text));

/// The detail line of [n] as the screen shows it.
String detailOf(AppNotification n) => notificationDetail(n.text);
