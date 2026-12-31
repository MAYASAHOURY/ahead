import 'package:ahead/domain/domain.dart';

/// What the signed-in account answered in S-9 during this app session, and
/// which question each explanation is on.
///
/// Contract v0.3 can't read earlier answers back, so without this a reopened
/// S-9 would show answered questions as open again. The demo repository also
/// keeps answers only until the app closes, so the two agree. Only one
/// account's answers are held: another account (the demo's past marks have
/// the same ids in every account) starts empty, and the previous account's
/// answers are dropped.
class PracticeMemory {
  final Map<String, AnswerFeedback> _answers = {};
  final Map<String, int> _questionIndex = {};

  static String? _accountId;
  static PracticeMemory? _session;

  /// The memory of [accountId] for this app session. A different account
  /// than the last call gets a new, empty memory.
  static PracticeMemory forAccount(String? accountId) {
    final session = _session;
    if (session != null && accountId == _accountId) return session;
    _accountId = accountId;
    return _session = PracticeMemory();
  }

  AnswerFeedback? answerOf(String questionId) => _answers[questionId];

  void rememberAnswer(String questionId, AnswerFeedback feedback) =>
      _answers[questionId] = feedback;

  /// The question [explanationId] is on, within 0…[count] - 1.
  int questionIndexOf(String explanationId, int count) {
    if (count <= 0) return 0;
    return (_questionIndex[explanationId] ?? 0).clamp(0, count - 1);
  }

  void rememberQuestionIndex(String explanationId, int index) =>
      _questionIndex[explanationId] = index;
}
