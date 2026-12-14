import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake/fake_test_utils.dart';

void main() {
  test('demo dependencies share state across repositories', () async {
    final deps = AppDependencies.demo(clock: morning, latency: Duration.zero);
    await deps.auth.signUpWithEmail(
      name: 'נועה',
      email: 'noa@example.com',
      password: 'test-only-pass',
    );
    await deps.connections.connectMoodle('noa-ok');
    await deps.connections.importCourses(['moodle-101', 'moodle-202']);
    await deps.assignments.setSubmitted('assignment-ds-2', submitted: true);

    final courses = await settled(deps.courses.watchMyCourses());
    expect((courses as Ready<List<Course>>).data, hasLength(2));

    final myDay = await settled(deps.myDay.watchMyDay());
    final upcoming = (myDay as Ready<MyDay>).data.upcomingAssignments;
    expect(
      upcoming
          .firstWhere((i) => i.assignment.id == 'assignment-ds-2')
          .submitted,
      isTrue,
    );

    expect(await deps.settings.deleteAllData(), const Ok<void>(null));
    expect(deps.auth.currentUser, isNull);
    expect(
      await settled(deps.courses.watchMyCourses()),
      isA<Empty<List<Course>>>(),
    );
  });

  group('each account has its own demo data', () {
    late AppDependencies deps;

    Future<void> signUp(String email) async {
      final result = await deps.auth.signUpWithEmail(
        name: 'נועה',
        email: email,
        password: 'test-only-pass1',
      );
      expect(result, isA<Ok<AppUser>>());
    }

    Future<bool> anySubmitted() async {
      final list = await settled(deps.assignments.watchAssignments());
      return (list as Ready<List<AssignmentItem>>).data.any((i) => i.submitted);
    }

    Future<Rating?> rating() async {
      final summary = await settled(deps.lectures.watchSummary('lecture-ds-6'));
      return (summary as Ready<LectureSummary>).data.myRating;
    }

    Future<void> useEverything() async {
      await deps.connections.connectMoodle('noa-ok');
      await deps.connections.importCourses(['moodle-101']);
      await deps.assignments.setSubmitted('assignment-ds-2', submitted: true);
      await deps.lectures.rateSummary('summary-ds-6', Rating.up);
      expect(await anySubmitted(), isTrue);
      expect(await rating(), Rating.up);
    }

    Future<void> expectNothingLeft() async {
      expect(
        await settled(deps.connections.watchConnections()),
        isA<Empty<List<Connection>>>(),
      );
      expect(
        await settled(deps.courses.watchMyCourses()),
        isA<Empty<List<Course>>>(),
      );
      expect(await anySubmitted(), isFalse);
      expect(await rating(), isNull);
    }

    setUp(() {
      deps = AppDependencies.demo(clock: morning, latency: Duration.zero);
    });

    test('another account sees nothing of the first (NFR-5)', () async {
      await signUp('noa@example.com');
      await useEverything();
      await deps.auth.signOut();

      await signUp('dana@example.com');
      await expectNothingLeft();
      await deps.auth.signOut();

      // The first account still has its own data.
      await deps.auth.signInWithEmail(
        email: 'noa@example.com',
        password: 'test-only-pass1',
      );
      expect(await anySubmitted(), isTrue);
      expect(await rating(), Rating.up);
      expect(
        await settled(deps.courses.watchMyCourses()),
        isA<Ready<List<Course>>>(),
      );
    });

    test('delete all data also removes marks and ratings (FR-17)', () async {
      await signUp('noa@example.com');
      await useEverything();
      expect(await deps.settings.deleteAllData(), const Ok<void>(null));
      await signUp('noa@example.com');
      await expectNothingLeft();
    });
  });
}
