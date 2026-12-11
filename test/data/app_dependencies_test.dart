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
}
