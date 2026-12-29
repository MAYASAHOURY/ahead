import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/lecture_mode.dart';

/// Lecture mode and "לא הבנתי" marks (S-8, FR-8, FR-9, US-4, NFR-2, NFR-9).
///
/// Marks are personal and never shared (PRD §11). Marking works offline: a
/// mark is saved on the device at once with [MarkSync.pending] and sent
/// later, so [markConfusion] never fails with `DomainErrorKind.network`.
abstract interface class LectureModeRepository {
  /// The lecture happening now per the calendar (FR-8). [Empty] when there is
  /// no lecture right now.
  Stream<Snapshot<LiveLecture>> watchLiveLecture();

  /// Saves a mark on [slide] of [lectureId] with the current time (FR-9).
  ///
  /// * Same lecture and slide again within [markUndoWindow]: returns the
  ///   existing mark with `duplicate: true` (US-4).
  /// * `invalidInput`: [slide] is outside 1…`slideCount`.
  /// * `notFound`: [lectureId] is not the lecture happening now.
  Future<Result<MarkReceipt>> markConfusion({
    required String lectureId,
    required int slide,
  });

  /// Removes a mark within [markUndoWindow] of when it was made.
  ///
  /// * `undoExpired`: the window has closed; the mark stays.
  /// * `notFound`: no such mark for the signed-in user.
  Future<Result<void>> undoMark(String markId);

  /// The signed-in user's marks on [lectureId], newest first. [Empty] when
  /// there are none.
  Stream<Snapshot<List<TrackedMark>>> watchMarks(String lectureId);
}
