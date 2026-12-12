import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

void main() {
  group('FakeMyDayRepository reproduces US-2', () {
    test('emits Loading first', () async {
      final repo = FakeMyDayRepository(clock: morning);
      expect(await repo.watchMyDay().first, isA<Loading<MyDay>>());
      await repo.dispose();
    });

    test(
      'normal: 10:00 lecture is "next lecture", 3-day assignment upcoming',
      () async {
        final repo = FakeMyDayRepository(clock: morning);
        final s = NoaScenario(morning());
        final snapshot = await settled(repo.watchMyDay());

        expect(snapshot, isA<Ready<MyDay>>());
        final ready = snapshot as Ready<MyDay>;
        expect(ready.sync.isOffline, isFalse);

        final day = ready.data;
        expect(day.nextLecture?.lecture, s.dsLecture6);
        expect(day.nextLecture?.lecture.start.hour, 10);
        expect(day.nextLecture?.courseName, 'מבני נתונים');
        expect(day.nextLecture?.summaryStatus, SummaryStatus.ready);
        expect(day.todayLectures.map((c) => c.lecture.id), [
          s.dsLecture6.id,
          s.osLecture4.id,
        ]);
        expect(
          day.upcomingAssignments.map((a) => a.assignment.id),
          [s.assignment2.id, s.labReport.id],
          reason:
              'due within 7 days, sorted by due date; project (10 d) excluded',
        );
        expect(
          day.upcomingAssignments.first.assignment.dueAt
              .difference(morning())
              .inDays,
          3,
        );
        expect(day.newNotifications.map((n) => n.type), [
          NotificationType.moodleChange,
        ]);
        expect(day.newNotifications.single.text, contains('←'));
        expect(day.isEmptyDay, isFalse);
        expect(day.notificationsEnabled, isTrue);
        await repo.dispose();
      },
    );

    test(
      'evening (PRD §8): next lecture is tomorrow 10:00 with summary ready',
      () async {
        final repo = FakeMyDayRepository(clock: evening);
        final day = (await settled(repo.watchMyDay()) as Ready<MyDay>).data;
        final s = NoaScenario(evening());
        expect(day.nextLecture?.lecture, s.dsLecture7);
        expect(day.nextLecture?.summaryStatus, SummaryStatus.ready);
        await repo.dispose();
      },
    );

    test('offline: cached data + "last updated HH:MM"', () async {
      final repo = FakeMyDayRepository(
        clock: morning,
        mode: FakeMyDayMode.offline,
      );
      final ready = await settled(repo.watchMyDay()) as Ready<MyDay>;
      expect(ready.sync.isOffline, isTrue);
      expect(ready.sync.lastUpdated, NoaScenario(morning()).lastSyncedAt);
      expect(hhmm(ready.sync.lastUpdated), '07:15');
      expect(ready.data.nextLecture, isNotNull, reason: 'cached data shown');
      expect(
        await repo.refresh(),
        const Err<void>(DomainError(DomainErrorKind.network)),
      );
      await repo.dispose();
    });

    test(
      'empty day: no lectures, nothing due this week, next assignment shown',
      () async {
        final repo = FakeMyDayRepository(
          clock: morning,
          mode: FakeMyDayMode.emptyDay,
        );
        final day = (await settled(repo.watchMyDay()) as Ready<MyDay>).data;
        expect(day.isEmptyDay, isTrue);
        expect(day.nextAssignment?.assignment.title, 'פרויקט סופי');
        expect(day.nextLecture, isNull);
        await repo.dispose();
      },
    );

    test('failure: no connection and nothing cached', () async {
      final repo = FakeMyDayRepository(
        clock: morning,
        mode: FakeMyDayMode.failure,
      );
      expect(
        await settled(repo.watchMyDay()),
        const Failed<MyDay>(DomainError(DomainErrorKind.network)),
      );
      await repo.dispose();
    });

    test(
      'notifications permission off is exposed for the banner (US-6)',
      () async {
        final repo = FakeMyDayRepository(
          clock: morning,
          notificationsEnabled: false,
        );
        final day = (await settled(repo.watchMyDay()) as Ready<MyDay>).data;
        expect(day.notificationsEnabled, isFalse);
        await repo.dispose();
      },
    );

    test('refresh (FR-5) and setMode re-emit to watchers', () async {
      var now = morning();
      final repo = FakeMyDayRepository(clock: () => now);
      final states = <Snapshot<MyDay>>[];
      final sub = repo.watchMyDay().listen(states.add);
      await flush();

      now = now.add(const Duration(minutes: 10));
      expect(await repo.refresh(), const Ok<void>(null));
      await flush();
      repo.setMode(FakeMyDayMode.failure);
      await flush();

      expect(states.first, isA<Loading<MyDay>>());
      final readies = states.whereType<Ready<MyDay>>().toList();
      expect(readies.length, 2);
      expect(readies.last.sync.lastUpdated, now);
      expect(states.last, isA<Failed<MyDay>>());
      await sub.cancel();
      await repo.dispose();
    });
  });
}
