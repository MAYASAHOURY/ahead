import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

/// Notifications center (S-6): contract v0.3 and the rules (48 h / 3 h
/// reminders, submitted, settings filters, no duplicates, one source for
/// My Day).
void main() {
  DateTime duringLecture() => DateTime(2026, 12, 15, 10, 20);

  group('FakeNotificationsRepository: contract v0.3', () {
    late FakeStore store;
    late FakeLectureModeRepository lectureMode;
    late FakePracticeRepository practice;
    late FakeNotificationsRepository notifications;
    String? account = 'account-a';

    setUp(() {
      account = 'account-a';
      store = FakeStore(clock: duringLecture);
      lectureMode = FakeLectureModeRepository(
        store: store,
        accountId: () => account,
      );
      practice = FakePracticeRepository(
        lectureMode: lectureMode,
        store: store,
        accountId: () => account,
      );
      notifications = FakeNotificationsRepository(
        practice: practice,
        store: store,
        accountId: () => account,
      );
    });

    tearDown(() => store.dispose());

    Future<List<AppNotification>> listed() async {
      final s = await settled(notifications.watchNotifications());
      return (s as Ready<List<AppNotification>>).data;
    }

    test(
      'lists the scenario and last week\'s explanation, newest first',
      () async {
        final list = await listed();
        expect(list.map((n) => n.type), [
          NotificationType.moodleChange,
          NotificationType.summaryReady,
          NotificationType.explanationReady,
        ]);
        final explanation = list.last;
        expect(explanation.targetId, 'lecture-ds-5');
        expect(explanation.read, isFalse);
        expect(list.every((n) => n.userId == 'account-a'), isTrue);
        for (var i = 1; i < list.length; i++) {
          expect(
            list[i - 1].createdAt.isAfter(list[i].createdAt) ||
                list[i - 1].createdAt == list[i].createdAt,
            isTrue,
          );
        }
      },
    );

    test(
      'a new mark adds "explanation ready" for its lecture (US-5)',
      () async {
        await lectureMode.markConfusion(lectureId: 'lecture-ds-6', slide: 12);
        final first = (await listed()).first;
        expect(first.type, NotificationType.explanationReady);
        expect(first.targetId, 'lecture-ds-6');
        expect(
          first.id,
          FakeNotificationsRepository.explanationReadyIdOf('lecture-ds-6'),
        );
      },
    );

    test('unread count follows markRead and markAllRead', () async {
      final counts = <int>[];
      final sub = notifications.watchUnreadCount().listen(counts.add);
      addTearDown(sub.cancel);
      await flush();
      expect(counts.last, 2);

      expect(
        await notifications.markRead('notification-deadline-moved'),
        const Ok<void>(null),
      );
      await flush();
      expect(counts.last, 1);

      expect(await notifications.markAllRead(), const Ok<void>(null));
      await flush();
      expect(counts.last, 0);
      expect((await listed()).every((n) => n.read), isTrue);
    });

    test('markRead on an unknown id → notFound', () async {
      expect(
        await notifications.markRead('notification-missing'),
        const Err<void>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('read state belongs to the account (NFR-5)', () async {
      await notifications.markAllRead();
      account = 'account-b';
      final list = await listed();
      expect(list.where((n) => !n.read), hasLength(2));
      expect(list.every((n) => n.userId == 'account-b'), isTrue);
    });

    test('clearAll resets what was read', () async {
      await notifications.markAllRead();
      notifications.clearAll();
      expect((await listed()).where((n) => !n.read), hasLength(2));
    });
  });

  test('demo wiring: a mark flows to practice and notifications', () async {
    final deps = AppDependencies.demo(
      clock: duringLecture,
      latency: Duration.zero,
    );
    final live = await settled(deps.lectureMode.watchLiveLecture());
    final lectureId = (live as Ready<LiveLecture>).data.lecture.id;

    final result = await deps.lectureMode.markConfusion(
      lectureId: lectureId,
      slide: 12,
    );
    expect(result.isOk, isTrue);

    final items = await settled(deps.practice.watchExplanations(lectureId));
    expect((items as Ready<List<ExplanationItem>>).data.single.mark.slide, 12);

    final list = await settled(deps.notifications.watchNotifications());
    expect(
      (list as Ready<List<AppNotification>>).data.first.targetId,
      lectureId,
    );
  });

  group('FakeNotificationsRepository: rules (FR-14, FR-15, FR-16)', () {
    late DateTime now;
    late FakeStore store;
    var settings = const UserSettings();
    final submitted = <String>{};
    // Due Wednesday 17 Dec 2026, 23:59.
    final due = DateTime(2026, 12, 17, 23, 59);
    late FakeNotificationsRepository repo;

    setUp(() {
      now = DateTime(2026, 12, 15, 10, 20);
      settings = const UserSettings();
      submitted.clear();
      store = FakeStore(clock: () => now);
      repo = FakeNotificationsRepository(
        store: store,
        settings: () => settings,
        submitted: submitted.contains,
        assignments: () => [
          Assignment(
            id: 'assignment-test',
            courseId: 'course-ds',
            title: 'מטלה 3',
            dueAt: due,
          ),
        ],
      );
    });

    tearDown(() => store.dispose());

    Future<List<AppNotification>> listed() async {
      final s = await settled(repo.watchNotifications());
      return s is Ready<List<AppNotification>> ? s.data : const [];
    }

    Future<List<String>> dueIds() async => [
      for (final n in await listed())
        if (n.type == NotificationType.assignmentDue) n.id,
    ];

    test('no reminder more than 48 h before the due date', () async {
      now = due.subtract(const Duration(hours: 48, minutes: 1));
      expect(await dueIds(), isEmpty);
    });

    test('48 h reminder, then the 3 h one, newest first (FR-14)', () async {
      now = due.subtract(const Duration(hours: 48));
      expect(await dueIds(), [
        FakeNotificationsRepository.dueIdOf('assignment-test', 48),
      ]);

      now = due.subtract(const Duration(hours: 3));
      expect(await dueIds(), [
        FakeNotificationsRepository.dueIdOf('assignment-test', 3),
        FakeNotificationsRepository.dueIdOf('assignment-test', 48),
      ]);
      final reminder = (await listed()).firstWhere(
        (n) => n.type == NotificationType.assignmentDue,
      );
      expect(reminder.targetId, 'assignment-test');
      expect(reminder.text, 'מטלה 3 · מבני נתונים');
      expect(reminder.createdAt, due.subtract(const Duration(hours: 3)));
    });

    test('no reminders after the due date', () async {
      now = due.add(const Duration(minutes: 1));
      expect(await dueIds(), isEmpty);
    });

    test('marking the assignment submitted removes its reminders', () async {
      now = due.subtract(const Duration(hours: 2));
      expect(await dueIds(), hasLength(2));
      submitted.add('assignment-test');
      expect(await dueIds(), isEmpty);
    });

    test('each type can be switched off in settings (FR-15)', () async {
      now = due.subtract(const Duration(hours: 2));
      Future<Set<NotificationType>> types() async => {
        for (final n in await listed()) n.type,
      };
      expect(await types(), {
        NotificationType.assignmentDue,
        NotificationType.moodleChange,
        NotificationType.summaryReady,
      });

      settings = const UserSettings(notifyAssignments: false);
      expect(await types(), isNot(contains(NotificationType.assignmentDue)));

      settings = const UserSettings(notifyMoodleChanges: false);
      expect(await types(), isNot(contains(NotificationType.moodleChange)));

      settings = const UserSettings(notifySummaryReady: false);
      expect(await types(), isNot(contains(NotificationType.summaryReady)));
    });

    test('a switched-off type is not counted and cannot be marked', () async {
      settings = const UserSettings(notifyMoodleChanges: false);
      final counts = <int>[];
      final sub = repo.watchUnreadCount().listen(counts.add);
      addTearDown(sub.cancel);
      await flush();
      expect(counts.last, 0);
      expect(
        await repo.markRead('notification-deadline-moved'),
        const Err<void>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('nothing is listed twice', () async {
      now = due.subtract(const Duration(hours: 1));
      final ids = (await listed()).map((n) => n.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('the detail line is data, never the title (S-6)', () async {
      final moved = (await listed()).firstWhere(
        (n) => n.type == NotificationType.moodleChange,
      );
      expect(moved.text, startsWith('מטלה 2 · מבני נתונים · '));
      expect(moved.text, isNot(contains('השתנה')));
      final summary = (await listed()).firstWhere(
        (n) => n.type == NotificationType.summaryReady,
      );
      expect(summary.text, 'מבני נתונים · הרצאה 7');
    });
  });

  test('demo: My Day counts the same unread notifications', () async {
    final deps = AppDependencies.demo(
      clock: duringLecture,
      latency: Duration.zero,
    );
    await deps.auth.signUpWithEmail(
      name: 'נועה',
      email: 'noa@example.com',
      password: 'test-only-pass',
    );
    Future<int> myDayCount() async {
      final s = await settled(deps.myDay.watchMyDay());
      return (s as Ready<MyDay>).data.newNotifications.length;
    }

    Future<int> centerCount() => deps.notifications.watchUnreadCount().first;

    // Unread: the moved deadline and last week's explanation.
    expect(await myDayCount(), await centerCount());
    expect(await centerCount(), 2);

    await deps.settings.updateSettings(
      const UserSettings(notifyMoodleChanges: false),
    );
    expect(await myDayCount(), 1);
    expect(await centerCount(), 1);

    await deps.notifications.markAllRead();
    expect(await myDayCount(), 0);
    expect(await centerCount(), 0);
  });
}
