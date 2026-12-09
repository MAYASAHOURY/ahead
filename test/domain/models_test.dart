import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

/// Round-trips [value] through JSON and checks equality + hashCode.
void expectJsonRoundTrip<T>(
  T value,
  Map<String, Object?> Function(T) toJson,
  T Function(Map<String, Object?>) fromJson,
) {
  final copy = fromJson(toJson(value));
  expect(copy, equals(value));
  expect(copy.hashCode, equals(value.hashCode));
}

void main() {
  final t = DateTime.utc(2026, 12, 15, 8, 30);

  group('ERD models: JSON round-trip and value equality', () {
    test('AppUser + UserSettings (USER)', () {
      const user = AppUser(
        id: 'u1',
        email: 'noa@example.com',
        name: 'נועה',
        settings: UserSettings(notifyMoodleChanges: false),
      );
      expectJsonRoundTrip(user, (u) => u.toJson(), AppUser.fromJson);
      expect(user.copyWith(name: 'נועה כ'), isNot(equals(user)));
      expect(const UserSettings().notifyAssignments, isTrue);
      expect(const UserSettings().notifySummaryReady, isTrue);
      expect(const UserSettings().notifyMoodleChanges, isTrue);
    });

    test('Connection (CONNECTION) has status but never a token', () {
      final connection = Connection(
        id: 'c1',
        userId: 'u1',
        type: ConnectionType.moodle,
        status: ConnectionStatus.connected,
        lastSync: t,
      );
      expectJsonRoundTrip(connection, (c) => c.toJson(), Connection.fromJson);
      expect(connection.isConnected, isTrue);
      // Security: tokens stay server-side (NFR-4).
      expect(
        connection.toJson().keys.where(
          (k) => k.toLowerCase().contains('token'),
        ),
        isEmpty,
      );
    });

    test('Course + Enrollment (COURSE, ENROLLMENT)', () {
      expectJsonRoundTrip(
        const Course(id: 'c', moodleId: 'm1', name: 'מבני נתונים'),
        (c) => c.toJson(),
        Course.fromJson,
      );
      expectJsonRoundTrip(
        const Enrollment(userId: 'u1', courseId: 'c'),
        (e) => e.toJson(),
        Enrollment.fromJson,
      );
    });

    test('Lecture (LECTURE) and "happening now" (FR-8)', () {
      final lecture = Lecture(
        id: 'l6',
        courseId: 'c',
        start: t,
        number: 6,
        topic: 'רקורסיה',
        end: t.add(const Duration(minutes: 90)),
        location: 'חדר 204',
      );
      expectJsonRoundTrip(lecture, (l) => l.toJson(), Lecture.fromJson);
      expect(lecture.isHappeningAt(t), isTrue);
      expect(lecture.isHappeningAt(t.add(const Duration(minutes: 89))), isTrue);
      expect(
        lecture.isHappeningAt(t.add(const Duration(minutes: 90))),
        isFalse,
      );
      expect(
        lecture.isHappeningAt(t.subtract(const Duration(minutes: 1))),
        isFalse,
      );
      final noEnd = Lecture(
        id: 'l',
        courseId: 'c',
        start: t,
        number: 1,
        topic: 'x',
      );
      expect(
        noEnd.isHappeningAt(t.add(const Duration(minutes: 89))),
        isTrue,
        reason: 'defaults to a 90-minute lecture',
      );
    });

    test('CourseMaterial (MATERIAL)', () {
      expectJsonRoundTrip(
        CourseMaterial(
          id: 'm',
          lectureId: 'l6',
          title: 'מצגת',
          url: 'https://moodle.example/x',
          updatedAt: t,
        ),
        (m) => m.toJson(),
        CourseMaterial.fromJson,
      );
    });

    test('Assignment + SubmissionStatus (ASSIGNMENT, SUBMISSION_STATUS)', () {
      expectJsonRoundTrip(
        Assignment(id: 'a', courseId: 'c', title: 'מטלה 2', dueAt: t),
        (a) => a.toJson(),
        Assignment.fromJson,
      );
      expectJsonRoundTrip(
        const SubmissionStatus(
          userId: 'u1',
          assignmentId: 'a',
          submitted: true,
        ),
        (s) => s.toJson(),
        SubmissionStatus.fromJson,
      );
    });

    test('LectureSummary (SUMMARY): 3 parts, status, personal rating', () {
      const summary = LectureSummary(
        id: 's',
        lectureId: 'l6',
        status: SummaryStatus.ready,
        previous: 'קודם',
        today: 'היום',
        link: 'קשר',
        myRating: Rating.up,
      );
      expectJsonRoundTrip(summary, (s) => s.toJson(), LectureSummary.fromJson);
      expect(summary.isReadable, isTrue);
      expect(
        const LectureSummary(
          id: 's',
          lectureId: 'l',
          status: SummaryStatus.noMaterials,
        ).isReadable,
        isFalse,
      );
      expect(summary.copyWith(myRating: Rating.down).myRating, Rating.down);
    });

    test('ConfusionMark, Explanation, PracticeQuestion, Answer', () {
      expectJsonRoundTrip(
        ConfusionMark(
          id: 'k',
          userId: 'u1',
          lectureId: 'l6',
          slide: 12,
          markedAt: t,
        ),
        (k) => k.toJson(),
        ConfusionMark.fromJson,
      );
      expectJsonRoundTrip(
        const Explanation(
          id: 'e',
          markId: 'k',
          body: 'הסבר',
          myRating: Rating.down,
        ),
        (e) => e.toJson(),
        Explanation.fromJson,
      );
      const question = PracticeQuestion(
        id: 'q',
        explanationId: 'e',
        question: 'מה סדר המעבר?',
        options: ['א', 'ב', 'ג', 'ד'],
        correct: 2,
      );
      expectJsonRoundTrip(
        question,
        (q) => q.toJson(),
        PracticeQuestion.fromJson,
      );
      expect(question.isValid, isTrue);
      expect(
        const PracticeQuestion(
          id: 'q',
          explanationId: 'e',
          question: '?',
          options: ['א', 'ב', 'ג', 'ד'],
          correct: 4,
        ).isValid,
        isFalse,
        reason: 'PRD §11: no valid correct answer → not shown',
      );
      expectJsonRoundTrip(
        const Answer(id: 'x', questionId: 'q', chosen: 2, isCorrect: true),
        (a) => a.toJson(),
        Answer.fromJson,
      );
    });

    test('AppNotification (NOTIFICATION)', () {
      final n = AppNotification(
        id: 'n',
        userId: 'u1',
        type: NotificationType.moodleChange,
        text: 'מועד ההגשה השתנה',
        read: false,
        createdAt: t,
        targetId: 'a',
      );
      expectJsonRoundTrip(n, (x) => x.toJson(), AppNotification.fromJson);
      expect(n.copyWith(read: true).read, isTrue);
    });
  });

  group('MyDay', () {
    test(
      'isEmptyDay only when no lectures today and nothing due this week',
      () {
        final empty = MyDay(
          date: t,
          todayLectures: const [],
          upcomingAssignments: const [],
          newNotifications: const [],
        );
        expect(empty.isEmptyDay, isTrue);
        final busy = MyDay(
          date: t,
          todayLectures: [
            LectureCard(
              lecture: Lecture(
                id: 'l',
                courseId: 'c',
                start: t,
                number: 1,
                topic: 'x',
              ),
              courseName: 'קורס',
              summaryStatus: SummaryStatus.ready,
            ),
          ],
          upcomingAssignments: const [],
          newNotifications: const [],
        );
        expect(busy.isEmptyDay, isFalse);
        expect(busy, isNot(equals(empty)));
      },
    );
  });
}
