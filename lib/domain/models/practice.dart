import 'package:ahead/domain/core/json.dart';
import 'package:ahead/domain/models/lecture_summary.dart';

/// PRD §11 ERD `CONFUSION_MARK` (id, userId, lectureId, slide, markedAt):
/// one "לא הבנתי" tap (FR-9). Personal; never shared.
final class ConfusionMark {
  const ConfusionMark({
    required this.id,
    required this.userId,
    required this.lectureId,
    required this.slide,
    required this.markedAt,
  });

  factory ConfusionMark.fromJson(Json json) => ConfusionMark(
    id: json['id']! as String,
    userId: json['userId']! as String,
    lectureId: json['lectureId']! as String,
    slide: json['slide']! as int,
    markedAt: dateFromJson(json['markedAt']),
  );

  final String id;
  final String userId;
  final String lectureId;
  final int slide;
  final DateTime markedAt;

  Json toJson() => {
    'id': id,
    'userId': userId,
    'lectureId': lectureId,
    'slide': slide,
    'markedAt': dateToJson(markedAt),
  };

  @override
  bool operator ==(Object other) =>
      other is ConfusionMark &&
      other.id == id &&
      other.userId == userId &&
      other.lectureId == lectureId &&
      other.slide == slide &&
      other.markedAt == markedAt;

  @override
  int get hashCode => Object.hash(id, userId, lectureId, slide, markedAt);
}

/// PRD §11 ERD `EXPLANATION` (id, markId, body, rating): AI explanation of a
/// marked slide, ≤250 words (FR-10). Rating is the user's own (FR-18).
final class Explanation {
  const Explanation({
    required this.id,
    required this.markId,
    required this.body,
    this.myRating,
  });

  factory Explanation.fromJson(Json json) => Explanation(
    id: json['id']! as String,
    markId: json['markId']! as String,
    body: json['body']! as String,
    myRating: json['myRating'] == null
        ? null
        : enumFromJson(Rating.values, json['myRating']),
  );

  final String id;
  final String markId;
  final String body;
  final Rating? myRating;

  Json toJson() => {
    'id': id,
    'markId': markId,
    'body': body,
    'myRating': myRating?.name,
  };

  @override
  bool operator ==(Object other) =>
      other is Explanation &&
      other.id == id &&
      other.markId == markId &&
      other.body == body &&
      other.myRating == myRating;

  @override
  int get hashCode => Object.hash(id, markId, body, myRating);
}

/// PRD §11 ERD `PRACTICE_QUESTION` (id, explanationId, question, options,
/// correct): multiple choice with 4 options (FR-11).
final class PracticeQuestion {
  const PracticeQuestion({
    required this.id,
    required this.explanationId,
    required this.question,
    required this.options,
    required this.correct,
  });

  factory PracticeQuestion.fromJson(Json json) => PracticeQuestion(
    id: json['id']! as String,
    explanationId: json['explanationId']! as String,
    question: json['question']! as String,
    options: (json['options']! as List<Object?>).cast<String>(),
    correct: json['correct']! as int,
  );

  final String id;
  final String explanationId;
  final String question;
  final List<String> options;

  /// Index into [options].
  final int correct;

  /// PRD §11: questions without a valid correct answer are not shown.
  bool get isValid =>
      options.length == 4 && correct >= 0 && correct < options.length;

  Json toJson() => {
    'id': id,
    'explanationId': explanationId,
    'question': question,
    'options': options,
    'correct': correct,
  };

  @override
  bool operator ==(Object other) =>
      other is PracticeQuestion &&
      other.id == id &&
      other.explanationId == explanationId &&
      other.question == question &&
      listEquals(other.options, options) &&
      other.correct == correct;

  @override
  int get hashCode => Object.hash(
    id,
    explanationId,
    question,
    Object.hashAll(options),
    correct,
  );
}

/// PRD §11 ERD `ANSWER` (id, questionId, chosen, isCorrect).
final class Answer {
  const Answer({
    required this.id,
    required this.questionId,
    required this.chosen,
    required this.isCorrect,
  });

  factory Answer.fromJson(Json json) => Answer(
    id: json['id']! as String,
    questionId: json['questionId']! as String,
    chosen: json['chosen']! as int,
    isCorrect: json['isCorrect']! as bool,
  );

  final String id;
  final String questionId;
  final int chosen;
  final bool isCorrect;

  Json toJson() => {
    'id': id,
    'questionId': questionId,
    'chosen': chosen,
    'isCorrect': isCorrect,
  };

  @override
  bool operator ==(Object other) =>
      other is Answer &&
      other.id == id &&
      other.questionId == questionId &&
      other.chosen == chosen &&
      other.isCorrect == isCorrect;

  @override
  int get hashCode => Object.hash(id, questionId, chosen, isCorrect);
}

/// Lifecycle of the AI explanation for one mark (FR-10, US-5).
enum ExplanationStatus {
  /// Being prepared after the lecture (PRD: ready within 15 minutes).
  preparing,

  /// The explanation and its 3 practice questions are available.
  ready,

  /// Empty or invalid AI output (US-5 error): "לא הצלחנו להכין הסבר" +
  /// retry + a link to the slide.
  failed,
}

/// One mark and the state of its explanation, as the S-9 list shows it.
final class ExplanationItem {
  const ExplanationItem({
    required this.mark,
    required this.status,
    this.explanation,
  });

  final ConfusionMark mark;
  final ExplanationStatus status;

  /// Non-null only when [status] is [ExplanationStatus.ready].
  final Explanation? explanation;

  @override
  bool operator ==(Object other) =>
      other is ExplanationItem &&
      other.mark == mark &&
      other.status == status &&
      other.explanation == explanation;

  @override
  int get hashCode => Object.hash(mark, status, explanation);

  @override
  String toString() => 'ExplanationItem(${mark.id}, ${status.name})';
}

/// Immediate feedback on one answer (FR-11). The first answer to a question
/// is final; asking again returns the same feedback.
final class AnswerFeedback {
  const AnswerFeedback({required this.chosen, required this.correct});

  /// The option the student chose.
  final int chosen;

  /// The correct option. Show it only after an answer was chosen.
  final int correct;

  bool get isCorrect => chosen == correct;

  @override
  bool operator ==(Object other) =>
      other is AnswerFeedback &&
      other.chosen == chosen &&
      other.correct == correct;

  @override
  int get hashCode => Object.hash(chosen, correct);

  @override
  String toString() => 'AnswerFeedback(chosen: $chosen, correct: $correct)';
}
