import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/my_day.dart';
import 'package:ahead/domain/repositories/assignments_repository.dart';

/// Fake [AssignmentsRepository] with the Noa scenario's assignments (FR-12,
/// FR-13, US-6). "מטלה 2" carries a moved deadline for the US-6 edge case.
/// The "submitted" marks live in memory only.
class FakeAssignmentsRepository implements AssignmentsRepository {
  FakeAssignmentsRepository({
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    FakeStore? store,
  }) : _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency);

  final FakeStore _store;
  final bool _ownsStore;
  final Set<String> _submitted = {};

  /// Whether the student marked [assignmentId] as submitted.
  bool isSubmitted(String assignmentId) => _submitted.contains(assignmentId);

  /// Clears every mark (used by the fake "delete all data").
  void clearAll() {
    _submitted.clear();
    _store.notify();
  }

  @override
  Stream<Snapshot<List<AssignmentItem>>> watchAssignments() => _store.watch(() {
    final items = itemsFor(NoaScenario(_store.clock()));
    final sync = SyncInfo(lastUpdated: _store.clock());
    return items.isEmpty ? Empty(sync: sync) : Ready(items, sync: sync);
  });

  @override
  Future<Result<void>> setSubmitted(
    String assignmentId, {
    required bool submitted,
  }) async {
    await _store.delay();
    final exists = NoaScenario(
      _store.clock(),
    ).assignments.any((a) => a.id == assignmentId);
    if (!exists) return const Err(DomainError(DomainErrorKind.notFound));
    if (submitted) {
      _submitted.add(assignmentId);
    } else {
      _submitted.remove(assignmentId);
    }
    _store.notify();
    return const Ok(null);
  }

  /// The scenario's assignments as list items, sorted by due date. Also used
  /// by the fake course page.
  List<AssignmentItem> itemsFor(NoaScenario s, {String? courseId}) =>
      noaAssignmentItems(s, courseId: courseId, submitted: isSubmitted);

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }
}

/// The [NoaScenario] assignments as list items sorted by due date, optionally
/// for one course. "מטלה 2" carries its moved deadline (US-6 edge).
List<AssignmentItem> noaAssignmentItems(
  NoaScenario scenario, {
  String? courseId,
  bool Function(String assignmentId)? submitted,
}) => [
  for (final a in scenario.assignments)
    if (courseId == null || a.courseId == courseId)
      AssignmentItem(
        assignment: a,
        courseName: NoaScenario.courseName(a.courseId),
        submitted: submitted?.call(a.id) ?? false,
        previousDueAt: a.id == scenario.assignment2.id
            ? scenario.assignment2PreviousDueAt
            : null,
      ),
]..sort((a, b) => a.assignment.dueAt.compareTo(b.assignment.dueAt));
