import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

void main() {
  group('FakeConnectionsRepository reproduces US-1', () {
    test('valid token: lists the courses, import connects Moodle', () async {
      final repo = FakeConnectionsRepository(clock: morning);
      final result = await repo.connectMoodle(
        ' ${FakeConnectionsRepository.validDemoInput} ',
      );
      expect(result, isA<Ok<List<MoodleCourseOption>>>());
      final options = (result as Ok<List<MoodleCourseOption>>).value;
      expect(options.map((o) => o.name), ['מבני נתונים', 'מערכות הפעלה']);

      expect(
        await repo.importCourses([options.first.moodleId]),
        const Ok<void>(null),
      );
      expect(repo.importedCourseIds, [options.first.moodleId]);

      final snapshot = await settled(repo.watchConnections());
      final list = (snapshot as Ready<List<Connection>>).data;
      expect(list.single.type, ConnectionType.moodle);
      expect(list.single.isConnected, isTrue);
      expect(list.single.lastSync, morning());
      await repo.dispose();
    });

    test('invalid or expired token: error and nothing saved', () async {
      final repo = FakeConnectionsRepository(clock: morning);
      expect(
        await repo.connectMoodle('wrong-or-expired'),
        const Err<List<MoodleCourseOption>>(
          DomainError(DomainErrorKind.invalidMoodleToken),
        ),
      );
      expect(
        await settled(repo.watchConnections()),
        isA<Empty<List<Connection>>>(),
      );
      expect(
        await repo.importCourses(['moodle-101']),
        const Err<void>(DomainError(DomainErrorKind.invalidMoodleToken)),
        reason: 'cannot import without a validated token',
      );
      await repo.dispose();
    });

    test('valid token but no active courses: Ok(empty list)', () async {
      final repo = FakeConnectionsRepository(clock: morning);
      expect(
        await repo.connectMoodle(FakeConnectionsRepository.noCoursesDemoInput),
        const Ok<List<MoodleCourseOption>>([]),
      );
      await repo.dispose();
    });

    test('cannot import a course that was not offered', () async {
      final repo = FakeConnectionsRepository(clock: morning);
      await repo.connectMoodle(FakeConnectionsRepository.validDemoInput);
      expect(
        await repo.importCourses(['someone-elses-course']),
        const Err<void>(DomainError(DomainErrorKind.permissionDenied)),
      );
      await repo.dispose();
    });

    test('calendar (FR-3): connect, cancel, disconnect', () async {
      final cancelled = FakeConnectionsRepository(
        clock: morning,
        calendarConsentGiven: false,
      );
      expect(
        await cancelled.connectCalendar(),
        const Err<void>(DomainError(DomainErrorKind.cancelled)),
      );
      await cancelled.dispose();

      final repo = FakeConnectionsRepository(clock: morning);
      expect(await repo.connectCalendar(), const Ok<void>(null));
      expect(
        await repo.disconnect(ConnectionType.calendar),
        const Ok<void>(null),
      );
      expect(
        await settled(repo.watchConnections()),
        isA<Empty<List<Connection>>>(),
      );
      await repo.dispose();
    });

    test('disconnecting Moodle forgets the imported courses', () async {
      final repo = FakeConnectionsRepository(clock: morning);
      await repo.connectMoodle(FakeConnectionsRepository.validDemoInput);
      await repo.importCourses(['moodle-101']);
      await repo.disconnect(ConnectionType.moodle);
      expect(repo.importedCourseIds, isEmpty);
      expect(
        await repo.importCourses(['moodle-101']),
        const Err<void>(DomainError(DomainErrorKind.invalidMoodleToken)),
      );
      await repo.dispose();
    });
  });
}
