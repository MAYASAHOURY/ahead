import 'package:ahead/data/fake/fake_assignments_repository.dart';
import 'package:ahead/data/fake/fake_connections_repository.dart';
import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/course.dart';
import 'package:ahead/domain/models/course_page.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/repositories/courses_repository.dart';

/// Fake [CoursesRepository]: the courses imported through [connections]
/// (FR-2) and their S-4 pages from the Noa scenario (FR-19).
///
/// Share one [FakeStore] with [connections] (and [assignments]) so imports,
/// disconnects and "submitted" marks show up here immediately.
class FakeCoursesRepository implements CoursesRepository {
  FakeCoursesRepository({
    required this.connections,
    this.assignments,
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    FakeStore? store,
  }) : _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency);

  final FakeConnectionsRepository connections;
  final FakeAssignmentsRepository? assignments;
  final FakeStore _store;
  final bool _ownsStore;

  List<Course> _myCourses() {
    if (!connections.isMoodleConnected) return const [];
    final ids = connections.importedCourseIds.toSet();
    return NoaScenario.courses.where((c) => ids.contains(c.moodleId)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Stream<Snapshot<List<Course>>> watchMyCourses() => _store.watch(() {
    final courses = _myCourses();
    final sync = SyncInfo(lastUpdated: _store.clock());
    return courses.isEmpty ? Empty(sync: sync) : Ready(courses, sync: sync);
  });

  @override
  Stream<Snapshot<CoursePage>> watchCoursePage(String courseId) =>
      _store.watch(() {
        final matches = _myCourses().where((c) => c.id == courseId);
        if (matches.isEmpty) {
          return const Failed(DomainError(DomainErrorKind.notFound));
        }
        final course = matches.first;
        final s = NoaScenario(_store.clock());
        final lectures = s.lectures
            .where((l) => l.courseId == course.id)
            .toList();
        final materialsByLecture = s.materials;
        final materials = <CourseMaterial>[
          for (final l in lectures) ...?materialsByLecture[l.id],
        ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        final items = noaAssignmentItems(
          s,
          courseId: course.id,
          submitted: assignments?.isSubmitted,
        );
        return Ready(
          CoursePage(
            course: course,
            lectures: lectures,
            materials: materials,
            assignments: items,
          ),
          sync: SyncInfo(lastUpdated: _store.clock()),
        );
      });

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }
}
