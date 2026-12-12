import 'package:ahead/domain/core/json.dart';
import 'package:ahead/domain/models/app_notification.dart';
import 'package:ahead/domain/models/assignment.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/lecture_summary.dart';

/// A lecture as shown on My Day: the lecture, its course name and its summary
/// status (so the card can offer "קרא סיכום").
final class LectureCard {
  const LectureCard({
    required this.lecture,
    required this.courseName,
    required this.summaryStatus,
  });

  final Lecture lecture;
  final String courseName;
  final SummaryStatus summaryStatus;

  @override
  bool operator ==(Object other) =>
      other is LectureCard &&
      other.lecture == lecture &&
      other.courseName == courseName &&
      other.summaryStatus == summaryStatus;

  @override
  int get hashCode => Object.hash(lecture, courseName, summaryStatus);
}

/// An assignment as shown in lists: with its course name and submitted flag.
final class AssignmentItem {
  const AssignmentItem({
    required this.assignment,
    required this.courseName,
    required this.submitted,
    this.previousDueAt,
  });

  final Assignment assignment;
  final String courseName;
  final bool submitted;

  /// The earlier deadline when the lecturer moved it (US-6 edge: "מועד ההגשה
  /// השתנה: 12.12 ← 15.12"). Null when the deadline never changed.
  final DateTime? previousDueAt;

  bool get deadlineChanged =>
      previousDueAt != null && previousDueAt != assignment.dueAt;

  AssignmentItem copyWith({bool? submitted}) => AssignmentItem(
    assignment: assignment,
    courseName: courseName,
    submitted: submitted ?? this.submitted,
    previousDueAt: previousDueAt,
  );

  @override
  bool operator ==(Object other) =>
      other is AssignmentItem &&
      other.assignment == assignment &&
      other.courseName == courseName &&
      other.submitted == submitted &&
      other.previousDueAt == previousDueAt;

  @override
  int get hashCode =>
      Object.hash(assignment, courseName, submitted, previousDueAt);
}

/// Everything the S-2 "היום שלי" screen shows (FR-4, US-2): the next lecture,
/// today's lectures, assignments due in the next 7 days and new notifications.
final class MyDay {
  const MyDay({
    required this.date,
    required this.todayLectures,
    required this.upcomingAssignments,
    required this.newNotifications,
    this.nextLecture,
    this.nextAssignment,
    this.notificationsEnabled = true,
  });

  /// The day being shown (local date).
  final DateTime date;

  /// The next lecture that hasn't ended yet. Shown as the "ההרצאה הבאה" card.
  final LectureCard? nextLecture;

  /// Today's lectures in time order.
  final List<LectureCard> todayLectures;

  /// Assignments due within the next 7 days, by due date, **including** ones
  /// the student marked submitted (`submitted: true`), so the UI can show
  /// them as done.
  final List<AssignmentItem> upcomingAssignments;

  /// The nearest assignment that is **not** marked submitted, even if it's
  /// more than 7 days away,
  /// for the empty-day message "אין היום הרצאות. המטלה הבאה: …" (US-2 edge).
  final AssignmentItem? nextAssignment;

  /// Unread notifications, newest first.
  final List<AppNotification> newNotifications;

  /// False when the OS notification permission is off: the UI shows the
  /// "התראות כבויות" banner (US-6 error case).
  final bool notificationsEnabled;

  /// US-2 edge case: no lectures today and nothing due this week.
  bool get isEmptyDay => todayLectures.isEmpty && upcomingAssignments.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is MyDay &&
      other.date == date &&
      other.nextLecture == nextLecture &&
      listEquals(other.todayLectures, todayLectures) &&
      listEquals(other.upcomingAssignments, upcomingAssignments) &&
      other.nextAssignment == nextAssignment &&
      listEquals(other.newNotifications, newNotifications) &&
      other.notificationsEnabled == notificationsEnabled;

  @override
  int get hashCode => Object.hash(
    date,
    nextLecture,
    Object.hashAll(todayLectures),
    Object.hashAll(upcomingAssignments),
    nextAssignment,
    Object.hashAll(newNotifications),
    notificationsEnabled,
  );
}
