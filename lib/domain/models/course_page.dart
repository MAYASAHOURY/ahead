import 'package:ahead/domain/models/course.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/my_day.dart';

/// Everything the S-4 course page shows for one course (FR-19): its lectures,
/// their materials and the course's assignments. View model, not an ERD
/// entity. Course announcements are not part of contract v0.1.
final class CoursePage {
  const CoursePage({
    required this.course,
    required this.lectures,
    required this.materials,
    required this.assignments,
  });

  final Course course;

  /// Sorted by start time.
  final List<Lecture> lectures;

  /// Materials of all the course's lectures, newest first.
  final List<CourseMaterial> materials;

  /// Sorted by due date.
  final List<AssignmentItem> assignments;

  @override
  bool operator ==(Object other) =>
      other is CoursePage &&
      other.course == course &&
      _listEquals(other.lectures, lectures) &&
      _listEquals(other.materials, materials) &&
      _listEquals(other.assignments, assignments);

  @override
  int get hashCode => Object.hash(
    course,
    Object.hashAll(lectures),
    Object.hashAll(materials),
    Object.hashAll(assignments),
  );

  @override
  String toString() => 'CoursePage(${course.id})';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
