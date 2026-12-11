import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';

/// Every repository the app needs, created once at start-up and handed to
/// the UI (the app shell exposes it to widgets). Screens depend only on the
/// `lib/domain` interfaces, so the Firebase implementations can replace the
/// fakes later without touching any screen.
///
/// Owner: Maya (contract). Reviewed by Dina.
class AppDependencies {
  const AppDependencies({
    required this.auth,
    required this.connections,
    required this.courses,
    required this.myDay,
    required this.lectures,
    required this.assignments,
    required this.settings,
  });

  /// **Demo mode** (Sprint 01): in-memory fakes with the fictional Noa
  /// scenario, wired to one shared store so every screen stays consistent
  /// (importing courses, marking an assignment submitted, deleting all
  /// data…). No network, no real accounts, no real Moodle; everything resets
  /// when the app restarts.
  factory AppDependencies.demo({
    DateTime Function()? clock,
    Duration latency = const Duration(milliseconds: 400),
  }) {
    final store = FakeStore(clock: clock, latency: latency);
    final auth = FakeAuthRepository(latency: latency);
    final connections = FakeConnectionsRepository(store: store);
    final assignments = FakeAssignmentsRepository(store: store);
    return AppDependencies(
      auth: auth,
      connections: connections,
      courses: FakeCoursesRepository(
        connections: connections,
        assignments: assignments,
        store: store,
      ),
      myDay: FakeMyDayRepository(
        store: store,
        submitted: assignments.isSubmitted,
      ),
      lectures: FakeLecturesRepository(clock: clock, latency: latency),
      assignments: assignments,
      settings: FakeSettingsRepository(
        auth: auth,
        connections: connections,
        assignments: assignments,
        store: store,
      ),
    );
  }

  final AuthRepository auth;
  final ConnectionsRepository connections;
  final CoursesRepository courses;
  final MyDayRepository myDay;
  final LecturesRepository lectures;
  final AssignmentsRepository assignments;
  final SettingsRepository settings;
}
