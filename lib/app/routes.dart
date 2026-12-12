/// Route paths for every screen in PRD §10 (S-1…S-10).
///
/// Tabs: בית (/) · לוח (/calendar) · קורסים (/courses) · מטלות (/assignments)
/// · עוד (/more). Every main action is ≤ 2 taps from My Day (NFR-12).
abstract final class AppRoutes {
  /// S-1 Sign-in & connect. Full screen, outside the tab shell.
  static const signIn = '/sign-in';

  /// S-2 My Day: the home route.
  static const myDay = '/';

  /// S-6 Notifications (1 tap from My Day).
  static const notifications = '/notifications';

  /// S-7 Pre-lecture summary (1 tap from My Day).
  static const summary = '/summary';

  /// S-8 Lecture mode (1 tap from My Day).
  static const lectureMode = '/lecture-mode';

  /// S-9 Explanation & practice (1 tap from My Day).
  static const practice = '/practice';

  /// S-3 Calendar tab.
  static const calendar = '/calendar';

  /// Courses tab: list of courses.
  static const courses = '/courses';

  /// S-4 Course page for [courseId] (2 taps: courses tab → course).
  static String course(String courseId) => '$courses/$courseId';

  /// S-5 Assignments tab.
  static const assignments = '/assignments';

  /// "More" tab.
  static const more = '/more';

  /// S-10 Settings & privacy (2 taps: more tab → settings).
  static const settings = '/more/settings';
}
