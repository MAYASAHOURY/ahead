import 'package:ahead/data/fake/fake_lecture_mode_repository.dart';
import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_practice_content.dart';
import 'package:ahead/data/fake/per_account.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/lecture_summary.dart';
import 'package:ahead/domain/models/practice.dart';
import 'package:ahead/domain/repositories/practice_repository.dart';

/// The account's practice state: which explanations failed or are still
/// being prepared, its ratings and its answers.
class _PracticeState {
  _PracticeState() : failed = {'mark-ds-5-s9'}, preparing = {'mark-ds-5-s15'};

  final Set<String> failed;
  final Set<String> preparing;

  /// Explanation id → rating (FR-18).
  final Map<String, Rating> ratings = {};

  /// Question id → chosen option.
  final Map<String, int> answers = {};
}

/// Fake [PracticeRepository] (S-9, FR-10, FR-11). **Mock only:** the
/// explanations and questions are hand-written demo texts
/// ([NoaPracticeContent]), not AI output, and nothing leaves the device.
///
/// It reads the marks of [lectureMode], so every "לא הבנתי" mark gets an
/// explanation. Last week's demo marks show all three states: slide 4 ready,
/// slide 9 failed, slide 15 preparing.
class FakePracticeRepository implements PracticeRepository {
  FakePracticeRepository({
    required this.lectureMode,
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    FakeStore? store,
    String? Function()? accountId,
  }) : _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency),
       _state = PerAccount(_PracticeState.new, accountId: accountId);

  final FakeLectureModeRepository lectureMode;
  final FakeStore _store;
  final bool _ownsStore;
  final PerAccount<_PracticeState> _state;

  static String explanationIdOf(String markId) => 'explanation-$markId';
  static String questionIdOf(String markId, int index) =>
      'question-$markId-$index';

  ExplanationStatus _statusOf(ConfusionMark mark) {
    final state = _state.current;
    if (state.failed.contains(mark.id) ||
        NoaPracticeContent.forLecture(mark.lectureId) == null) {
      return ExplanationStatus.failed;
    }
    if (state.preparing.contains(mark.id)) return ExplanationStatus.preparing;
    return ExplanationStatus.ready;
  }

  ExplanationItem _itemOf(ConfusionMark mark) {
    final status = _statusOf(mark);
    if (status != ExplanationStatus.ready) {
      return ExplanationItem(mark: mark, status: status);
    }
    final id = explanationIdOf(mark.id);
    return ExplanationItem(
      mark: mark,
      status: status,
      explanation: Explanation(
        id: id,
        markId: mark.id,
        body: NoaPracticeContent.forLecture(mark.lectureId)!.body(mark.slide),
        myRating: _state.current.ratings[id],
      ),
    );
  }

  /// The signed-in account's mark with [markId], or null.
  ConfusionMark? _markById(String markId) {
    for (final m in lectureMode.allMarks) {
      if (m.id == markId) return m;
    }
    return null;
  }

  /// The ready mark behind [explanationId], or null.
  ConfusionMark? _readyMarkOf(String explanationId) {
    for (final m in lectureMode.allMarks) {
      if (explanationIdOf(m.id) == explanationId &&
          _statusOf(m) == ExplanationStatus.ready) {
        return m;
      }
    }
    return null;
  }

  List<PracticeQuestion> _questionsOf(ConfusionMark mark) {
    final content = NoaPracticeContent.forLecture(mark.lectureId)!;
    return [
      for (var i = 0; i < content.questions.length; i++)
        PracticeQuestion(
          id: questionIdOf(mark.id, i + 1),
          explanationId: explanationIdOf(mark.id),
          question: content.questions[i].question,
          options: content.questions[i].options,
          correct: content.questions[i].correct,
        ),
    ];
  }

  /// The ready explanations of the signed-in account. Used by the fake
  /// notifications repository ("explanation ready", US-5).
  List<ExplanationItem> get readyItems => [
    for (final m in lectureMode.allMarks)
      if (_statusOf(m) == ExplanationStatus.ready) _itemOf(m),
  ];

  @override
  Stream<Snapshot<List<ExplanationItem>>> watchExplanations(String lectureId) =>
      _store.watch(() {
        final marks = lectureMode.marksOf(lectureId)
          ..sort((a, b) {
            final bySlide = a.slide.compareTo(b.slide);
            return bySlide != 0 ? bySlide : a.markedAt.compareTo(b.markedAt);
          });
        final sync = SyncInfo(lastUpdated: _store.clock());
        return marks.isEmpty
            ? Empty(sync: sync)
            : Ready([for (final m in marks) _itemOf(m)], sync: sync);
      });

  @override
  Future<Result<void>> retryExplanation(String markId) async {
    await _store.delay();
    final mark = _markById(markId);
    if (mark == null) return const Err(DomainError(DomainErrorKind.notFound));
    if (_statusOf(mark) != ExplanationStatus.failed ||
        NoaPracticeContent.forLecture(mark.lectureId) == null) {
      return const Err(DomainError(DomainErrorKind.invalidInput));
    }
    _state.current.failed.remove(markId);
    _store.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> rateExplanation(
    String explanationId,
    Rating rating,
  ) async {
    await _store.delay();
    if (_readyMarkOf(explanationId) == null) {
      return const Err(DomainError(DomainErrorKind.notFound));
    }
    _state.current.ratings[explanationId] = rating;
    _store.notify();
    return const Ok(null);
  }

  @override
  Stream<Snapshot<List<PracticeQuestion>>> watchPractice(
    String explanationId,
  ) => _store.watch(() {
    final mark = _readyMarkOf(explanationId);
    if (mark == null) {
      return const Failed(DomainError(DomainErrorKind.notFound));
    }
    return Ready(
      _questionsOf(mark),
      sync: SyncInfo(lastUpdated: _store.clock()),
    );
  });

  @override
  Future<Result<AnswerFeedback>> answer({
    required String questionId,
    required int option,
  }) async {
    PracticeQuestion? question;
    for (final m in lectureMode.allMarks) {
      if (_statusOf(m) != ExplanationStatus.ready) continue;
      for (final q in _questionsOf(m)) {
        if (q.id == questionId) question = q;
      }
    }
    if (question == null) {
      return const Err(DomainError(DomainErrorKind.notFound));
    }
    if (option < 0 || option >= question.options.length) {
      return const Err(DomainError(DomainErrorKind.invalidInput));
    }
    _state.current.answers[questionId] = option;
    _store.notify();
    return Ok(AnswerFeedback(chosen: option, correct: question.correct));
  }

  /// Clears the account's practice state (used by the fake "delete all
  /// data").
  void clearAll() {
    _state.clearCurrent();
    _store.notify();
  }

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }
}
