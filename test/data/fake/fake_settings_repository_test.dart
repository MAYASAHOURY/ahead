import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

void main() {
  group('FakeSettingsRepository (FR-15, FR-17, US-7)', () {
    late FakeStore store;
    late FakeAuthRepository auth;
    late FakeConnectionsRepository connections;
    late FakeAssignmentsRepository assignments;
    late FakeSettingsRepository settings;

    setUp(() async {
      store = FakeStore(clock: morning);
      auth = FakeAuthRepository();
      connections = FakeConnectionsRepository(store: store);
      assignments = FakeAssignmentsRepository(store: store);
      settings = FakeSettingsRepository(
        auth: auth,
        connections: connections,
        assignments: assignments,
        store: store,
      );
      await auth.signUpWithEmail(
        name: 'נועה',
        email: 'noa@example.com',
        password: 'test-only-pass',
      );
    });

    tearDown(() async {
      await auth.dispose();
      await store.dispose();
    });

    test('defaults: every notification type on', () async {
      final snapshot = await settled(settings.watchSettings());
      expect((snapshot as Ready<UserSettings>).data, const UserSettings());
    });

    test('turning a type off is saved and kept after sign-in again', () async {
      const off = UserSettings(notifySummaryReady: false);
      expect(await settings.updateSettings(off), const Ok<void>(null));
      expect(
        ((await settled(settings.watchSettings())) as Ready<UserSettings>).data,
        off,
      );
      await auth.signOut();
      await auth.signInWithEmail(
        email: 'noa@example.com',
        password: 'test-only-pass',
      );
      expect(auth.currentUser!.settings, off);
    });

    test('signed out: permissionDenied', () async {
      await auth.signOut();
      expect(
        await settled(settings.watchSettings()),
        const Failed<UserSettings>(
          DomainError(DomainErrorKind.permissionDenied),
        ),
      );
      expect(
        await settings.deleteAllData(),
        const Err<void>(DomainError(DomainErrorKind.permissionDenied)),
      );
    });

    test('delete all data: connections, marks and account gone', () async {
      await connections.connectMoodle(FakeConnectionsRepository.validDemoInput);
      await connections.importCourses(['moodle-101']);
      await assignments.setSubmitted('assignment-ds-2', submitted: true);

      expect(await settings.deleteAllData(), const Ok<void>(null));

      expect(auth.currentUser, isNull);
      expect(connections.isMoodleConnected, isFalse);
      expect(connections.importedCourseIds, isEmpty);
      expect(assignments.isSubmitted('assignment-ds-2'), isFalse);
      expect(
        await auth.signInWithEmail(
          email: 'noa@example.com',
          password: 'test-only-pass',
        ),
        const Err<AppUser>(DomainError(DomainErrorKind.invalidCredentials)),
      );
    });

    test(
      'offline: deletion fails with network and nothing is deleted',
      () async {
        settings.offline = true;
        expect(
          await settings.deleteAllData(),
          const Err<void>(DomainError(DomainErrorKind.network)),
        );
        expect(auth.currentUser, isNotNull);
      },
    );
  });
}
