import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/practice/practice_memory.dart';
import 'package:ahead/features/practice/practice_screen.dart';
import 'package:ahead/features/practice/practice_sections.dart';

import '../../helpers/pump_he.dart';

final AppLocalizations he = lookupAppLocalizations(const Locale('he'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// Monday 14.12.2026, 12:00: a week after "מבני נתונים" lecture 5
/// (רשימות מקושרות, 7.12, 10:00-11:30).
final DateTime kNow = DateTime(2026, 12, 14, 12);
final NoaScenario noa = NoaScenario(kNow);
final SyncInfo sync = SyncInfo(lastUpdated: kNow);
final Lecture ds5 = noa.dsLecture5;

/// A "לא הבנתי" mark on [slide] of lecture 5, made at 10:[minute].
ConfusionMark mark(int slide, {int minute = 18}) => ConfusionMark(
  id: 'mark-$slide',
  userId: 'u-noa',
  lectureId: ds5.id,
  slide: slide,
  markedAt: DateTime(2026, 12, 7, 10, minute),
);

String explanationIdOf(ConfusionMark mark) => 'explanation-${mark.id}';

/// The explanation text of [slide]. It holds a formula, as real ones do.
String bodyOf(int slide) =>
    'שקופית $slide: כדי להגיע לאיבר ה-k עוברים על k צמתים, כלומר O(k).';

ExplanationItem ready(ConfusionMark mark, {Rating? rating}) => ExplanationItem(
  mark: mark,
  status: ExplanationStatus.ready,
  explanation: Explanation(
    id: explanationIdOf(mark),
    markId: mark.id,
    body: bodyOf(mark.slide),
    myRating: rating,
  ),
);

ExplanationItem preparing(ConfusionMark mark) =>
    ExplanationItem(mark: mark, status: ExplanationStatus.preparing);

ExplanationItem failed(ConfusionMark mark) =>
    ExplanationItem(mark: mark, status: ExplanationStatus.failed);

/// The 3 questions of an explanation (FR-11): the correct options are ג, ב
/// and ג.
List<PracticeQuestion> questionsOf(String explanationId) => [
  PracticeQuestion(
    id: '$explanationId-q1',
    explanationId: explanationId,
    question: 'מה הסיבוכיות של גישה לאיבר ה-k ברשימה מקושרת?',
    options: const ['O(1)', 'O(log k)', 'O(k)', 'O(k²)'],
    correct: 2,
  ),
  PracticeQuestion(
    id: '$explanationId-q2',
    explanationId: explanationId,
    question: 'מה צריך לשנות כדי להוסיף צומת אחרי צומת p?',
    options: const [
      'להזיז את כל האיברים',
      'שני מצביעים',
      'למיין את הרשימה',
      'להקצות מערך חדש',
    ],
    correct: 1,
  ),
  PracticeQuestion(
    id: '$explanationId-q3',
    explanationId: explanationId,
    question: 'מה היתרון של רשימה מקושרת על פני מערך?',
    options: const [
      'גישה מהירה לפי אינדקס',
      'פחות זיכרון',
      'הוספה ומחיקה זולות',
      'האיברים ממוינים',
    ],
    correct: 2,
  ),
];

/// Test-only [PracticeRepository] (lib/data/fake is Maya's). It follows
/// contract v0.3: items by slide, `retryExplanation` → `invalidInput` when
/// the explanation did not fail and `notFound` for an unknown mark, and the
/// first answer is final. A test can give fixed snapshots, make a call fail,
/// hold calls in flight ([gate]) or change the items ([setItem]).
class StubPractice implements PracticeRepository {
  StubPractice({
    List<ExplanationItem> items = const [],
    this.itemSnapshots = const [],
    this.questionSnapshots = const {},
    Map<String, int> answered = const {},
    this.offline = false,
    this.retryError,
    this.rateError,
    this.answerError,
  }) : _items = [...items],
       _answers = {...answered};

  /// Fixed snapshots, one per `watchExplanations` call; once they run out
  /// the stream shows the stub's items, live.
  final List<Snapshot<List<ExplanationItem>>> itemSnapshots;

  /// Fixed question snapshots per explanation id, one per `watchPractice`
  /// call; once they run out, [questionsOf] the ready explanation.
  final Map<String, List<Snapshot<List<PracticeQuestion>>>> questionSnapshots;

  bool offline;
  DomainError? retryError;
  DomainError? rateError;
  DomainError? answerError;

  /// Holds every call (retry, rate, answer) until completed.
  Completer<void>? gate;

  final List<ExplanationItem> _items;
  final Map<String, int> _answers;
  final _changes = StreamController<void>.broadcast();

  var explanationWatches = 0;
  final practiceWatches = <String, int>{};
  final retries = <String>[];
  final rates = <(String, Rating)>[];
  final answers = <(String, int)>[];

  List<ExplanationItem> get items => List.unmodifiable(_items);

  /// Replaces the item of [item]'s mark and tells every watcher.
  void setItem(ExplanationItem item) {
    final i = _items.indexWhere((x) => x.mark.id == item.mark.id);
    if (i < 0) {
      _items.add(item);
    } else {
      _items[i] = item;
    }
    _changes.add(null);
  }

  void dispose() => unawaited(_changes.close());

  Snapshot<List<ExplanationItem>> _read() {
    final s = SyncInfo(lastUpdated: kNow, isOffline: offline);
    if (_items.isEmpty) return Empty(sync: s);
    return Ready(
      [..._items]..sort((a, b) => a.mark.slide - b.mark.slide),
      sync: s,
    );
  }

  @override
  Stream<Snapshot<List<ExplanationItem>>> watchExplanations(String lectureId) {
    final index = explanationWatches++;
    if (index < itemSnapshots.length) {
      return Stream.value(itemSnapshots[index]);
    }
    StreamSubscription<void>? changes;
    late final StreamController<Snapshot<List<ExplanationItem>>> out;
    out = StreamController<Snapshot<List<ExplanationItem>>>(
      onListen: () {
        out.add(_read());
        changes = _changes.stream.listen((_) => out.add(_read()));
      },
      onCancel: () async {
        await changes?.cancel();
        await out.close();
      },
    );
    return out.stream;
  }

  ExplanationItem? _itemOfMark(String markId) {
    for (final item in _items) {
      if (item.mark.id == markId) return item;
    }
    return null;
  }

  ExplanationItem? _readyItemOf(String explanationId) {
    for (final item in _items) {
      if (item.status == ExplanationStatus.ready &&
          item.explanation?.id == explanationId) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<Result<void>> retryExplanation(String markId) async {
    retries.add(markId);
    await gate?.future;
    final error = retryError;
    if (error != null) return Err(error);
    final item = _itemOfMark(markId);
    if (item == null) return const Err(DomainError(DomainErrorKind.notFound));
    if (item.status != ExplanationStatus.failed) {
      return const Err(DomainError(DomainErrorKind.invalidInput));
    }
    setItem(preparing(item.mark));
    return const Ok(null);
  }

  @override
  Future<Result<void>> rateExplanation(
    String explanationId,
    Rating rating,
  ) async {
    rates.add((explanationId, rating));
    await gate?.future;
    final error = rateError;
    if (error != null) return Err(error);
    final item = _readyItemOf(explanationId);
    if (item == null) return const Err(DomainError(DomainErrorKind.notFound));
    setItem(ready(item.mark, rating: rating));
    return const Ok(null);
  }

  @override
  Stream<Snapshot<List<PracticeQuestion>>> watchPractice(String explanationId) {
    final index = practiceWatches[explanationId] ?? 0;
    practiceWatches[explanationId] = index + 1;
    final fixed = questionSnapshots[explanationId] ?? const [];
    if (index < fixed.length) return Stream.value(fixed[index]);
    if (_readyItemOf(explanationId) == null) {
      return Stream.value(const Failed(DomainError(DomainErrorKind.notFound)));
    }
    return Stream.value(Ready(questionsOf(explanationId), sync: sync));
  }

  PracticeQuestion? _question(String questionId) {
    for (final item in _items) {
      final id = item.explanation?.id;
      if (id == null) continue;
      final fixed = questionSnapshots[id];
      final lists = [
        if (fixed != null)
          for (final s in fixed)
            if (s case Ready(:final data)) data,
        questionsOf(id),
      ];
      for (final list in lists) {
        for (final q in list) {
          if (q.id == questionId) return q;
        }
      }
    }
    return null;
  }

  @override
  Future<Result<AnswerFeedback>> answer({
    required String questionId,
    required int option,
  }) async {
    answers.add((questionId, option));
    await gate?.future;
    final error = answerError;
    if (error != null) return Err(error);
    final question = _question(questionId);
    if (question == null) {
      return const Err(DomainError(DomainErrorKind.notFound));
    }
    if (option < 0 || option >= question.options.length) {
      return const Err(DomainError(DomainErrorKind.invalidInput));
    }
    // The first answer is final (contract v0.3).
    final chosen = _answers.putIfAbsent(questionId, () => option);
    return Ok(AnswerFeedback(chosen: chosen, correct: question.correct));
  }
}

/// Test-only [LecturesRepository]: [lecture] snapshots, one per
/// `watchLecture` call (the last one repeats). Null: never emits.
class StubLectures implements LecturesRepository {
  StubLectures([this.lecture]);

  final List<Snapshot<Lecture>>? lecture;
  var watches = 0;

  @override
  Stream<Snapshot<Lecture>> watchLecture(String lectureId) {
    final list = lecture;
    if (list == null) return StreamController<Snapshot<Lecture>>().stream;
    final i = watches < list.length ? watches : list.length - 1;
    watches++;
    return Stream.value(list[i]);
  }

  @override
  Stream<Snapshot<LectureSummary>> watchSummary(String lectureId) =>
      const Stream.empty();

  @override
  Stream<Snapshot<List<CourseMaterial>>> watchMaterials(String lectureId) =>
      const Stream.empty();

  @override
  Future<Result<void>> rateSummary(String summaryId, Rating rating) async =>
      const Err(DomainError(DomainErrorKind.unknown));
}

/// Test-only [CoursesRepository]: Noa's two courses, or [snapshot].
class StubCourses implements CoursesRepository {
  StubCourses([this.snapshot]);

  final Snapshot<List<Course>>? snapshot;

  @override
  Stream<Snapshot<List<Course>>> watchMyCourses() =>
      Stream.value(snapshot ?? Ready(NoaScenario.courses, sync: sync));

  @override
  Stream<Snapshot<CoursePage>> watchCoursePage(String courseId) =>
      const Stream.empty();
}

/// What the screen asked to open.
class Opened {
  final courses = <String>[];
  var materials = 0;
}

/// Pumps S-9 for lecture 5 in Hebrew (RTL) on a phone-sized view, and lets
/// the streams arrive (no time passes).
Future<Opened> pumpPractice(
  WidgetTester tester,
  StubPractice practice, {
  StubLectures? lectures,
  StubCourses? courses,
  PracticeMemory? memory,
  Size size = kPhoneSize,
  Locale locale = const Locale('he'),
}) async {
  usePhoneView(tester, size: size);
  addTearDown(practice.dispose);
  final opened = Opened();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: PracticeScreen(
        lectureId: ds5.id,
        practice: practice,
        lectures: lectures ?? StubLectures([Ready(ds5, sync: sync)]),
        courses: courses ?? StubCourses(),
        memory: memory ?? PracticeMemory(),
        onOpenCourse: opened.courses.add,
        onOpenMaterials: () => opened.materials++,
      ),
    ),
  );
  await settle(tester);
  return opened;
}

/// Lets streams and calls answer: a few frames, no time passing.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
  }
}

/// The card of [mark] in the list.
Finder cardOf(ConfusionMark mark) =>
    find.byKey(ValueKey('practice.explanation.${mark.id}'));

/// [finder] inside the card of [mark].
Finder inCard(ConfusionMark mark, Finder finder) =>
    find.descendant(of: cardOf(mark), matching: finder);

/// Option [index] (0 = א) of [questionId].
Finder option(String questionId, int index) =>
    find.byKey(ValueKey('practice.option.$questionId.$index'));

const retryKey = ValueKey('practice.retry');
const nextKey = ValueKey('practice.next');
const rateUpKey = ValueKey('practice.rate.up');
const rateDownKey = ValueKey('practice.rate.down');

/// Scrolls [finder] into view and taps it, then lets the answer arrive and
/// any scroll it starts finish ("לשאלה הבאה" brings the question into view).
Future<void> tapInList(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
  await tester.pump(const Duration(milliseconds: 300));
  await settle(tester);
}

/// The text of an option or explanation as the screen shows it.
String shown(String text) => isolateLtrRuns(text);

/// Text inside the snackbar.
Finder inSnackBar(String text) =>
    find.descendant(of: find.byType(SnackBar), matching: find.text(text));
