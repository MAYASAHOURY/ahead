import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';

/// Every repository the app needs, created once at start-up and handed to
/// the UI (the app shell exposes it to widgets). Screens depend only on the
/// `lib/domain` interfaces, so the Firebase implementations can replace the
/// fakes later without touching any screen.
///
/// Owner: Maya (contract). Reviewed by Dina.
class AppDependencies {
  /// The lecture-cycle repositories (contract v0.3) are optional so code that
  /// builds the dependencies by hand keeps working; when left out, each gets
  /// its own standalone fake.
  AppDependencies({
    required this.auth,
    required this.connections,
    required this.courses,
    required this.myDay,
    required this.lectures,
    required this.assignments,
    required this.settings,
    LectureModeRepository? lectureMode,
    PracticeRepository? practice,
    NotificationsRepository? notifications,
  }) : lectureMode = lectureMode ?? FakeLectureModeRepository(),
       notifications = notifications ?? FakeNotificationsRepository(),
       practice =
           practice ??
           FakePracticeRepository(lectureMode: FakeLectureModeRepository());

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
    // Connections, marks and ratings belong to the signed-in account.
    String? accountId() => auth.currentUser?.id;
    final connections = FakeConnectionsRepository(
      store: store,
      accountId: accountId,
    );
    final assignments = FakeAssignmentsRepository(
      store: store,
      accountId: accountId,
    );
    final lectureMode = FakeLectureModeRepository(
      store: store,
      accountId: accountId,
      demoAlwaysLive: true,
    );
    final practice = FakePracticeRepository(
      lectureMode: lectureMode,
      store: store,
      accountId: accountId,
    );
    final notifications = FakeNotificationsRepository(
      practice: practice,
      settings: () => auth.currentUser?.settings ?? const UserSettings(),
      submitted: assignments.isSubmitted,
      store: store,
      accountId: accountId,
    );
    final lectures = FakeLecturesRepository(
      clock: clock,
      latency: latency,
      accountId: accountId,
    );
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
        unreadNotifications: () => notifications.unread,
      ),
      lectures: lectures,
      assignments: assignments,
      settings: FakeSettingsRepository(
        auth: auth,
        connections: connections,
        assignments: assignments,
        lectures: lectures,
        lectureMode: lectureMode,
        practice: practice,
        notifications: notifications,
        store: store,
      ),
      lectureMode: lectureMode,
      practice: practice,
      notifications: notifications,
    );
  }

  final AuthRepository auth;
  final ConnectionsRepository connections;
  final CoursesRepository courses;
  final MyDayRepository myDay;
  final LecturesRepository lectures;
  final AssignmentsRepository assignments;
  final SettingsRepository settings;

  /// Lecture mode and "לא הבנתי" marks (S-8). Mock in demo mode.
  final LectureModeRepository lectureMode;

  /// Explanations and practice after a lecture (S-9). Mock in demo mode.
  final PracticeRepository practice;

  /// The in-app notifications center (S-6). Mock in demo mode: no FCM.
  final NotificationsRepository notifications;
}
