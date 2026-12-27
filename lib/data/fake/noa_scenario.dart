import 'package:ahead/domain/models/app_notification.dart';
import 'package:ahead/domain/models/app_user.dart';
import 'package:ahead/domain/models/assignment.dart';
import 'package:ahead/domain/models/course.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/lecture_summary.dart';
import 'package:ahead/domain/models/practice.dart';

/// Deterministic **fake** data for the PRD §8 "Noa" scenario and the US-2
/// examples. Every date is relative to [now], so the scenario works on any
/// day. Fake data only: no real students, courses or Moodle accounts.
///
/// Timeline (relative to today):
/// * today 10:00–11:30, Data Structures lecture 6 "רקורסיה" (summary ready)
/// * today 14:00–15:30, Operating Systems lecture 4 (summary preparing)
/// * tomorrow 10:00, Data Structures lecture 7 "עצים" (summary ready; trees
///   rely on recursion, as in the PRD scenario)
/// * day +2 14:00, Operating Systems lecture 5 (no materials yet)
/// * last week, Data Structures lecture 5: three "לא הבנתי" marks (slides 4,
///   9 and 15) for the explanation and practice screens
/// * assignments due in 3 days ("מטלה 2", deadline moved by 3 days), in 6 days
///   ("דוח מעבדה") and in 10 days ("פרויקט סופי")
class NoaScenario {
  NoaScenario(this.now);

  final DateTime now;

  static const String userId = 'user-noa';

  /// Local time on day [dayOffset] relative to [now].
  DateTime at(int dayOffset, int hour, [int minute = 0]) =>
      DateTime(now.year, now.month, now.day + dayOffset, hour, minute);

  /// When the (fake) device last synced. Used by the offline state.
  DateTime get lastSyncedAt => now.subtract(const Duration(minutes: 75));

  AppUser get user =>
      const AppUser(id: userId, email: 'noa@example.com', name: 'נועה');

  // --- courses ------------------------------------------------------------------
  static const Course dataStructures = Course(
    id: 'course-ds',
    moodleId: 'moodle-101',
    name: 'מבני נתונים',
  );
  static const Course operatingSystems = Course(
    id: 'course-os',
    moodleId: 'moodle-202',
    name: 'מערכות הפעלה',
  );
  static const List<Course> courses = [dataStructures, operatingSystems];

  static String courseName(String courseId) =>
      courses.firstWhere((c) => c.id == courseId).name;

  // --- lectures -----------------------------------------------------------------
  /// Last week (contract v0.2): its materials arrived after the lecture, so
  /// the summary is partial (PRD §14).
  Lecture get dsLecture5 => Lecture(
    id: 'lecture-ds-5',
    courseId: dataStructures.id,
    start: at(-7, 10),
    end: at(-7, 11, 30),
    number: 5,
    topic: 'רשימות מקושרות',
    location: 'חדר 204',
  );

  /// Last week (contract v0.2): the summary failed 6 times → unavailable.
  Lecture get osLecture3 => Lecture(
    id: 'lecture-os-3',
    courseId: operatingSystems.id,
    start: at(-7, 14),
    end: at(-7, 15, 30),
    number: 3,
    topic: 'תהליכים וחוטים',
    location: 'חדר 112',
  );

  Lecture get dsLecture6 => Lecture(
    id: 'lecture-ds-6',
    courseId: dataStructures.id,
    start: at(0, 10),
    end: at(0, 11, 30),
    number: 6,
    topic: 'רקורסיה',
    location: 'חדר 204',
  );

  Lecture get osLecture4 => Lecture(
    id: 'lecture-os-4',
    courseId: operatingSystems.id,
    start: at(0, 14),
    end: at(0, 15, 30),
    number: 4,
    topic: 'תזמון תהליכים',
    location: 'חדר 112',
  );

  Lecture get dsLecture7 => Lecture(
    id: 'lecture-ds-7',
    courseId: dataStructures.id,
    start: at(1, 10),
    end: at(1, 11, 30),
    number: 7,
    topic: 'עצים',
    location: 'חדר 204',
  );

  Lecture get osLecture5 => Lecture(
    id: 'lecture-os-5',
    courseId: operatingSystems.id,
    start: at(2, 14),
    end: at(2, 15, 30),
    number: 5,
    topic: 'ניהול זיכרון',
    location: 'חדר 112',
  );

  List<Lecture> get lectures =>
      [dsLecture5, osLecture3, dsLecture6, osLecture4, dsLecture7, osLecture5]
        ..sort((a, b) => a.start.compareTo(b.start));

  // --- summaries and materials --------------------------------------------------
  /// One summary per [SummaryStatus]; all are demo samples, not AI output.
  Map<String, LectureSummary> get summaries => {
    dsLecture5.id: LectureSummary(
      id: 'summary-ds-5',
      lectureId: dsLecture5.id,
      status: SummaryStatus.partial,
      origin: SummaryOrigin.sample,
      previous: 'מערכים דינמיים.',
      today: 'לפי הסילבוס: רשימות מקושרות, הוספה ומחיקה של איברים.',
      link: 'רשימה מקושרת פותרת את בעיית ההגדלה של מערך דינמי.',
    ),
    osLecture3.id: LectureSummary(
      id: 'summary-os-3',
      lectureId: osLecture3.id,
      status: SummaryStatus.unavailable,
      origin: SummaryOrigin.sample,
    ),
    dsLecture6.id: LectureSummary(
      id: 'summary-ds-6',
      lectureId: dsLecture6.id,
      status: SummaryStatus.ready,
      origin: SummaryOrigin.sample,
      previous: 'רשימות מקושרות ומעבר על איברים.',
      today: 'רקורסיה, תנאי עצירה וקריאות חוזרות.',
      link: 'רקורסיה היא דרך טבעית לעבור על רשימות מקושרות.',
    ),
    osLecture4.id: const LectureSummary(
      id: 'summary-os-4',
      lectureId: 'lecture-os-4',
      status: SummaryStatus.preparing,
      origin: SummaryOrigin.sample,
    ),
    dsLecture7.id: LectureSummary(
      id: 'summary-ds-7',
      lectureId: dsLecture7.id,
      status: SummaryStatus.ready,
      origin: SummaryOrigin.sample,
      previous: 'רקורסיה ותנאי עצירה.',
      today: 'עצים בינאריים, מעברים inorder, preorder ו-postorder.',
      link: 'מעברים על עצים כתובים באופן רקורסיבי, לכן כדאי לרענן רקורסיה.',
    ),
    osLecture5.id: const LectureSummary(
      id: 'summary-os-5',
      lectureId: 'lecture-os-5',
      status: SummaryStatus.noMaterials,
      origin: SummaryOrigin.sample,
    ),
  };

  Map<String, List<CourseMaterial>> get materials => {
    dsLecture6.id: [
      CourseMaterial(
        id: 'material-ds-6-slides',
        lectureId: dsLecture6.id,
        title: 'מצגת הרצאה 6',
        url: 'https://moodle.example/mod/resource/view.php?id=6001',
        updatedAt: at(-1, 18),
      ),
    ],
    osLecture4.id: [
      CourseMaterial(
        id: 'material-os-4-slides',
        lectureId: osLecture4.id,
        title: 'מצגת הרצאה 4',
        url: 'https://moodle.example/mod/resource/view.php?id=4001',
        updatedAt: at(-1, 20),
      ),
    ],
    dsLecture7.id: [
      CourseMaterial(
        id: 'material-ds-7-slides',
        lectureId: dsLecture7.id,
        title: 'מצגת הרצאה 7: עצים',
        url: 'https://moodle.example/mod/resource/view.php?id=7001',
        updatedAt: at(0, 9),
      ),
    ],
    osLecture5.id: const [],
    dsLecture5.id: [
      CourseMaterial(
        id: 'material-ds-5-slides',
        lectureId: dsLecture5.id,
        title: 'מצגת הרצאה 5',
        url: 'https://moodle.example/mod/resource/view.php?id=5001',
        updatedAt: at(-6, 21),
      ),
    ],
    osLecture3.id: [
      CourseMaterial(
        id: 'material-os-3-slides',
        lectureId: osLecture3.id,
        title: 'מצגת הרצאה 3',
        url: 'https://moodle.example/mod/resource/view.php?id=3001',
        updatedAt: at(-8, 19),
      ),
    ],
  };

  // --- lecture mode (contract v0.3) -------------------------------------------
  /// Slides in each lecture's deck (fake numbers for the slide picker).
  static const Map<String, int> slideCounts = {
    'lecture-ds-5': 24,
    'lecture-os-3': 20,
    'lecture-ds-6': 30,
    'lecture-os-4': 26,
    'lecture-ds-7': 28,
    'lecture-os-5': 22,
  };

  /// Last week's "לא הבנתי" marks in Data Structures lecture 5, so the
  /// explanation and practice screens have content before any new mark.
  /// [accountId] owns them (each demo account gets its own copy).
  List<ConfusionMark> pastMarks(String accountId) => [
    ConfusionMark(
      id: 'mark-ds-5-s4',
      userId: accountId,
      lectureId: dsLecture5.id,
      slide: 4,
      markedAt: at(-7, 10, 18),
    ),
    ConfusionMark(
      id: 'mark-ds-5-s9',
      userId: accountId,
      lectureId: dsLecture5.id,
      slide: 9,
      markedAt: at(-7, 10, 41),
    ),
    ConfusionMark(
      id: 'mark-ds-5-s15',
      userId: accountId,
      lectureId: dsLecture5.id,
      slide: 15,
      markedAt: at(-7, 11, 7),
    ),
  ];

  // --- assignments --------------------------------------------------------------
  Assignment get assignment2 => Assignment(
    id: 'assignment-ds-2',
    courseId: dataStructures.id,
    title: 'מטלה 2',
    dueAt: at(3, 23, 59),
  );

  /// The deadline before the lecturer moved it (US-6 edge case).
  DateTime get assignment2PreviousDueAt =>
      assignment2.dueAt.subtract(const Duration(days: 3));

  Assignment get labReport => Assignment(
    id: 'assignment-os-lab',
    courseId: operatingSystems.id,
    title: 'דוח מעבדה',
    dueAt: at(6, 23, 59),
  );

  Assignment get finalProject => Assignment(
    id: 'assignment-ds-project',
    courseId: dataStructures.id,
    title: 'פרויקט סופי',
    dueAt: at(10, 23, 59),
  );

  List<Assignment> get assignments => [assignment2, labReport, finalProject];

  // --- notifications ------------------------------------------------------------
  List<AppNotification> get notifications => [
    AppNotification(
      id: 'notification-deadline-moved',
      userId: userId,
      type: NotificationType.moodleChange,
      text:
          'מועד ההגשה השתנה: מטלה 2 · '
          '${ddMM(assignment2PreviousDueAt)} ← ${ddMM(assignment2.dueAt)}',
      read: false,
      createdAt: at(0, 7, 30),
      targetId: assignment2.id,
    ),
    AppNotification(
      id: 'notification-summary-ready',
      userId: userId,
      type: NotificationType.summaryReady,
      text: 'הסיכום להרצאה 7 במבני נתונים מוכן',
      read: true,
      createdAt: at(0, 7),
      targetId: dsLecture7.id,
    ),
  ];

  /// "15.12"-style date used in Hebrew UI texts.
  static String ddMM(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
}
