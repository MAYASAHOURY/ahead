import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/practice.dart';

/// How long a "לא הבנתי" mark can be undone, and the window in which a second
/// tap on the same slide counts as the same mark (FR-9, US-4).
const Duration markUndoWindow = Duration(seconds: 10);

/// Whether a mark has reached the backend yet (NFR-9: no mark is ever lost).
enum MarkSync {
  /// Saved on the device, waiting to be sent (e.g. offline).
  pending,

  /// Stored on the backend.
  synced,
}

/// The lecture happening now according to the calendar (FR-8), with what
/// lecture mode needs to show it.
final class LiveLecture {
  const LiveLecture({
    required this.lecture,
    required this.courseName,
    required this.slideCount,
  });

  final Lecture lecture;
  final String courseName;

  /// Number of slides in the lecture's deck; the slide picker offers
  /// 1…[slideCount]. Always at least 1.
  final int slideCount;

  @override
  bool operator ==(Object other) =>
      other is LiveLecture &&
      other.lecture == lecture &&
      other.courseName == courseName &&
      other.slideCount == slideCount;

  @override
  int get hashCode => Object.hash(lecture, courseName, slideCount);

  @override
  String toString() =>
      'LiveLecture(${lecture.id}, $courseName, slides: $slideCount)';
}

/// A "לא הבנתי" mark plus its sync and undo state.
final class TrackedMark {
  const TrackedMark({
    required this.mark,
    required this.sync,
    required this.undoUntil,
  });

  final ConfusionMark mark;
  final MarkSync sync;

  /// `mark.markedAt + markUndoWindow`. After this moment `undoMark` returns
  /// `DomainErrorKind.undoExpired`.
  final DateTime undoUntil;

  /// Whether "undo" may still be offered at [now].
  bool canUndoAt(DateTime now) => now.isBefore(undoUntil);

  @override
  bool operator ==(Object other) =>
      other is TrackedMark &&
      other.mark == mark &&
      other.sync == sync &&
      other.undoUntil == undoUntil;

  @override
  int get hashCode => Object.hash(mark, sync, undoUntil);

  @override
  String toString() =>
      'TrackedMark(${mark.id}, slide ${mark.slide}, ${sync.name})';
}

/// What `markConfusion` returns.
final class MarkReceipt {
  const MarkReceipt({required this.mark, required this.duplicate});

  final TrackedMark mark;

  /// True when the same slide of the same lecture was already marked within
  /// [markUndoWindow]: no new mark was created and [mark] is the existing one
  /// (US-4: a double tap gives one mark).
  final bool duplicate;

  @override
  bool operator ==(Object other) =>
      other is MarkReceipt &&
      other.mark == mark &&
      other.duplicate == duplicate;

  @override
  int get hashCode => Object.hash(mark, duplicate);

  @override
  String toString() => 'MarkReceipt($mark, duplicate: $duplicate)';
}
