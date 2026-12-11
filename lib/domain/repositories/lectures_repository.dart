import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/lecture_summary.dart';

/// Lectures, their materials and pre-lecture summaries: the read side for
/// S-7 (FR-6, FR-7, FR-18, US-3). Write paths (lecture mode, confusion marks)
/// arrive as a later contract slice (Maya's Week 3 feature).
abstract interface class LecturesRepository {
  /// One lecture. [Failed] with notFound if it isn't visible to this user.
  Stream<Snapshot<Lecture>> watchLecture(String lectureId);

  /// The summary for [lectureId]. Always [Ready] once loaded; check
  /// `LectureSummary.status`: preparing, ready, noMaterials, unavailable or
  /// partial (US-3 normal / error / edge).
  Stream<Snapshot<LectureSummary>> watchSummary(String lectureId);

  /// The lecture's original materials, for the "החומרים המקוריים" link and the
  /// "summary in preparation" state. [Empty] when there are none yet.
  Stream<Snapshot<List<CourseMaterial>>> watchMaterials(String lectureId);

  /// Saves the signed-in user's 👍/👎 for a summary (FR-18). Calling it again
  /// replaces the previous rating. Errors: notFound, network.
  Future<Result<void>> rateSummary(String summaryId, Rating rating);
}
