import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/course.dart';
import 'package:ahead/domain/models/course_page.dart';

/// The student's imported courses and the course page (FR-2, FR-19, S-4).
///
/// Courses are added only by importing them from Moodle through
/// `ConnectionsRepository.importCourses` (FR-2). There is no manual "create
/// course": the PRD has none.
abstract interface class CoursesRepository {
  /// The courses the signed-in student imported, sorted by name.
  /// [Empty] when Moodle is not connected or no course was imported.
  Stream<Snapshot<List<Course>>> watchMyCourses();

  /// The S-4 page for [courseId]. [Failed] with `notFound` when the course is
  /// not one of the student's imported courses (NFR-5).
  Stream<Snapshot<CoursePage>> watchCoursePage(String courseId);
}
