import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

/// Contract v0.3, notifications center (S-6). Reminder rules (48 h / 3 h),
/// settings filters and de-duplication get their own tests with the logic.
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
}
