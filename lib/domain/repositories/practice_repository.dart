import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/lecture_summary.dart';
import 'package:ahead/domain/models/practice.dart';

/// Explanations and practice after a lecture (S-9, FR-10, FR-11, FR-18,
/// US-5). One explanation per "לא הבנתי" mark, each with exactly 3
/// multiple-choice questions. Explanations are AI-generated in the product;
/// the UI always labels them as such.
abstract interface class PracticeRepository {
  /// One item per mark of the signed-in user on [lectureId], ordered by
  /// slide. [Empty] when there are no marks (US-5: no notification; general
  /// practice is offered on the course page).
  Stream<Snapshot<List<ExplanationItem>>> watchExplanations(String lectureId);

  /// Prepares a failed explanation again.
  ///
  /// * `invalidInput`: the explanation did not fail.
  /// * `notFound`: no such mark for the signed-in user.
  Future<Result<void>> retryExplanation(String markId);

  /// The student's own 👍/👎 on an explanation (FR-18); can be changed.
  /// `notFound` when the explanation isn't ready or isn't the user's.
  Future<Result<void>> rateExplanation(String explanationId, Rating rating);

  /// The 3 practice questions of a ready explanation. `Failed(notFound)`
  /// when the explanation isn't ready or isn't the user's.
  Stream<Snapshot<List<PracticeQuestion>>> watchPractice(String explanationId);

  /// Checks an answer and returns immediate feedback (FR-11).
  ///
  /// * The first answer is final; calling again returns the same feedback.
  /// * `invalidInput`: [option] is not one of the question's options.
  /// * `notFound`: no such question for the signed-in user.
  Future<Result<AnswerFeedback>> answer({
    required String questionId,
    required int option,
  });
}
