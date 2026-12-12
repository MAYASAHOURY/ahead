import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/my_day.dart';

/// Assignments from all courses and the "submitted" marking (FR-12, FR-13,
/// S-5).
///
/// ahead is read-only towards Moodle: "submitted" is the student's own
/// marking in ahead (`SUBMISSION_STATUS`), never a submission to Moodle.
abstract interface class AssignmentsRepository {
  /// All assignments of the student's courses, sorted by due date (earliest
  /// first), including ones already past due. [Empty] when there are none.
  Stream<Snapshot<List<AssignmentItem>>> watchAssignments();

  /// Marks [assignmentId] as submitted or not (FR-13; "undo" is
  /// `submitted: false`). Errors: notFound, network.
  Future<Result<void>> setSubmitted(
    String assignmentId, {
    required bool submitted,
  });
}
