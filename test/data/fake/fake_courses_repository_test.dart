import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

void main() {
  group('FakeCoursesRepository (FR-2, FR-19)', () {
    late FakeStore store;
    late FakeConnectionsRepository connections;
    late FakeAssignmentsRepository assignments;
    late FakeCoursesRepository courses;

    setUp(() {
      store = FakeStore(clock: morning);
      connections = FakeConnectionsRepository(store: store);
      assignments = FakeAssignmentsRepository(store: store);
      courses = FakeCoursesRepository(
        connections: connections,
        assignments: assignments,
        store: store,
      );
    });

    tearDown(() => store.dispose());

    Future<void> importAll() async {
      final options =
          (await connections.connectMoodle(
                    FakeConnectionsRepository.validDemoInput,
                  )
                  as Ok<List<MoodleCourseOption>>)
              .value;
      await connections.importCourses([for (final o in options) o.moodleId]);
    }

    test('no Moodle connection: no courses', () async {
      expect(
        await settled(courses.watchMyCourses()),
        isA<Empty<List<Course>>>(),
      );
    });

    test('imported courses appear, and only those', () async {
      await connections.connectMoodle(FakeConnectionsRepository.validDemoInput);
      await connections.importCourses(['moodle-202']);
      final snapshot = await settled(courses.watchMyCourses());
      expect((snapshot as Ready<List<Course>>).data.map((c) => c.name), [
        'מערכות הפעלה',
      ]);
    });

    test('importing later updates an open list', () async {
      final states = <Snapshot<List<Course>>>[];
      final sub = courses.watchMyCourses().listen(states.add);
      await flush();
      expect(states.last, isA<Empty<List<Course>>>());
      await importAll();
      await flush();
      expect((states.last as Ready<List<Course>>).data, hasLength(2));
      await sub.cancel();
    });

    test(
      'course page: lectures, materials and the course assignments',
      () async {
        await importAll();
        await assignments.setSubmitted('assignment-ds-2', submitted: true);
        final snapshot = await settled(courses.watchCoursePage('course-ds'));
        final page = (snapshot as Ready<CoursePage>).data;
        expect(page.course.name, 'מבני נתונים');
        expect(page.lectures.map((l) => l.number), [5, 6, 7]);
        expect(page.materials, hasLength(3));
        expect(page.assignments.map((a) => a.assignment.title), [
          'מטלה 2',
          'פרויקט סופי',
        ]);
        expect(page.assignments.first.submitted, isTrue);
      },
    );

    test('a course that is not mine: notFound (NFR-5)', () async {
      await connections.connectMoodle(FakeConnectionsRepository.validDemoInput);
      await connections.importCourses(['moodle-202']);
      expect(
        await settled(courses.watchCoursePage('course-ds')),
        const Failed<CoursePage>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('disconnecting Moodle removes the courses', () async {
      await importAll();
      await connections.disconnect(ConnectionType.moodle);
      expect(
        await settled(courses.watchMyCourses()),
        isA<Empty<List<Course>>>(),
      );
    });
  });
}
