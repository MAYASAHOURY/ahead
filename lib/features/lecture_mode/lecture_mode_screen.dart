import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_sections.dart';
import 'package:ahead/features/lecture_mode/slide_memory.dart';

/// S-8 "מצב הרצאה" (FR-8, FR-9, US-4, NFR-2, NFR-9; PRD §10).
///
/// One big "לא הבנתי" button marks the chosen slide at once, with no
/// confirmation dialog. A mark can be undone from a snackbar with a countdown
/// until its window closes ([markUndoWindow]). Another tap on the same slide
/// inside that window adds no second mark: the repository answers
/// `duplicate: true` and the screen says so gently.
///
/// Every [Snapshot] of the live lecture is handled: loading, ready (fresh or
/// offline), empty ("אין הרצאה כרגע") and failed. When the lecture ends while
/// the screen is open (the repository sends [Empty] or another lecture, or a
/// mark comes back `notFound`), the screen says "ההרצאה הסתיימה" and offers
/// explanations and practice (S-9).
class LectureModeScreen extends StatefulWidget {
  const LectureModeScreen({
    required this.repository,
    required this.onOpenPractice,
    this.slideMemory,
    this.clock,
    super.key,
  });

  final LectureModeRepository repository;

  /// Opens explanations and practice (S-9) for the given lecture id. This is
  /// also how a lecture is ended: "end lecture" is navigation only (contract
  /// v0.3, #49).
  final ValueChanged<String> onOpenPractice;

  /// Keeps the chosen slide between visits. Defaults to [SlideMemory.session].
  final SlideMemory? slideMemory;

  /// Injectable "now" for the undo countdown (tests). Defaults to the device
  /// clock.
  final DateTime Function()? clock;

  @override
  State<LectureModeScreen> createState() => _LectureModeScreenState();
}

class _LectureModeScreenState extends State<LectureModeScreen> {
  /// This screen's own snackbar host: "undo" belongs to S-8 and must not
  /// follow the student to another screen (as in D2).
  final GlobalKey<ScaffoldMessengerState> _messenger = GlobalKey();

  StreamSubscription<Snapshot<LiveLecture>>? _liveSubscription;
  Snapshot<LiveLecture> _live = const Loading();

  /// The lecture being marked: the first live lecture this screen showed.
  LiveLecture? _lecture;

  /// True once [_lecture] is no longer the lecture happening now.
  var _ended = false;

  /// Another lecture that is live now (back-to-back lectures).
  LiveLecture? _nextLecture;

  StreamSubscription<Snapshot<List<TrackedMark>>>? _marksSubscription;
  Snapshot<List<TrackedMark>> _marks = const Loading();

  var _slide = 1;

  /// A mark is on its way: another tap waits for it (one mark per tap).
  var _marking = false;

  /// The slide just marked, while the button confirms it.
  int? _confirmedSlide;
  Timer? _confirmTimer;

  /// Seconds left to undo the latest mark, for the snackbar's countdown.
  final ValueNotifier<int> _secondsLeft = ValueNotifier(0);
  Timer? _countdown;

  SlideMemory get _memory => widget.slideMemory ?? SlideMemory.session;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _watchLive();
  }

  @override
  void didUpdateWidget(LectureModeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) {
      _forgetLecture();
      _watchLive();
    }
  }

  @override
  void dispose() {
    unawaited(_liveSubscription?.cancel());
    unawaited(_marksSubscription?.cancel());
    _confirmTimer?.cancel();
    _countdown?.cancel();
    _secondsLeft.dispose();
    super.dispose();
  }

  void _watchLive() {
    unawaited(_liveSubscription?.cancel());
    _live = const Loading();
    _liveSubscription = widget.repository.watchLiveLecture().listen(_onLive);
  }

  void _retry() => setState(() {
    _forgetLecture();
    _watchLive();
  });

  void _forgetLecture() {
    unawaited(_marksSubscription?.cancel());
    _marksSubscription = null;
    _marks = const Loading();
    _lecture = null;
    _ended = false;
    _nextLecture = null;
  }

  void _onLive(Snapshot<LiveLecture> snapshot) {
    setState(() {
      _live = snapshot;
      final current = _lecture;
      if (snapshot case Ready(:final data)) {
        if (current == null) {
          _start(data);
        } else if (data.lecture.id == current.lecture.id) {
          // The same lecture is live (again, after Empty or another
          // lecture): marking comes back, with its slide and its marks, and
          // a way to another lecture no longer applies.
          _lecture = data;
          _slide = _slide.clamp(1, data.slideCount);
          _ended = false;
          _nextLecture = null;
        } else {
          _ended = true;
          _nextLecture = data;
        }
      } else if (snapshot is Empty<LiveLecture> && current != null) {
        _ended = true;
        _nextLecture = null;
      }
      // Loading or Failed during a lecture: keep marking. Marks are saved on
      // the device (contract v0.3), so a hiccup here doesn't stop them.
    });
  }

  /// Starts marking in [live]: its remembered slide and its marks.
  void _start(LiveLecture live) {
    _hideUndo();
    _lecture = live;
    _ended = false;
    _nextLecture = null;
    _confirmTimer?.cancel();
    _confirmedSlide = null;
    _slide = _memory.slideFor(live.lecture.id, live.slideCount);
    _watchMarks(live.lecture.id);
  }

  void _watchMarks(String lectureId) {
    unawaited(_marksSubscription?.cancel());
    _marks = const Loading();
    _marksSubscription = widget.repository
        .watchMarks(lectureId)
        .listen((snapshot) => setState(() => _marks = snapshot));
  }

  void _retryMarks() {
    final lecture = _lecture;
    if (lecture == null) return;
    setState(() => _watchMarks(lecture.lecture.id));
  }

  void _switchToNext() {
    final next = _nextLecture;
    if (next == null) return;
    setState(() => _start(next));
  }

  void _setSlide(int slide) {
    final lecture = _lecture;
    if (lecture == null) return;
    _memory.remember(lecture.lecture.id, slide);
    setState(() => _slide = slide);
  }

  Future<void> _mark() async {
    final lecture = _lecture;
    if (lecture == null || _ended || _marking) return;
    final slide = _slide;
    _marking = true;
    final Result<MarkReceipt> result;
    try {
      result = await widget.repository.markConfusion(
        lectureId: lecture.lecture.id,
        slide: slide,
      );
    } finally {
      _marking = false;
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok(value: final receipt):
        unawaited(HapticFeedback.lightImpact());
        if (!receipt.duplicate) _confirm(slide);
        _showUndo(receipt);
      case Err(error: DomainError(kind: DomainErrorKind.notFound)):
        setState(() => _ended = true);
        _showMessage(l10n.lectureModeEndedNotSaved);
      case Err(error: DomainError(kind: DomainErrorKind.invalidInput)):
        _showMessage(l10n.lectureModeInvalidSlide);
      case Err():
        _showMessage(l10n.lectureModeMarkFailed);
    }
  }

  /// Shows "שקופית N סומנה" on the button for a moment (NFR-2).
  void _confirm(int slide) {
    _confirmTimer?.cancel();
    setState(() => _confirmedSlide = slide);
    _confirmTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _confirmedSlide = null);
    });
  }

  /// The snackbar for a new or repeated mark: its message, "ביטול" and the
  /// seconds left until the undo window closes.
  void _showUndo(MarkReceipt receipt) {
    final messenger = _messenger.currentState;
    if (messenger == null) return;
    final l10n = AppLocalizations.of(context);
    final tracked = receipt.mark;
    final message = receipt.duplicate
        ? l10n.lectureModeDuplicate
        : l10n.lectureModeMarked(tracked.mark.slide);
    final left = tracked.undoUntil.difference(_now());
    if (left <= Duration.zero) {
      _showMessage(message);
      return;
    }
    _stopCountdown();
    _secondsLeft.value = _wholeSeconds(left);
    messenger
      // At once, not after the previous snackbar's exit animation (NFR-2).
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: left,
          content: UndoCountdown(
            message: message,
            hint: l10n.lectureModeUndoHint(markUndoWindow.inSeconds),
            secondsLeft: _secondsLeft,
            total: markUndoWindow.inSeconds,
          ),
          action: SnackBarAction(
            key: const ValueKey('lecture-mode.undo'),
            label: l10n.lectureModeUndo,
            onPressed: () => unawaited(_undo(tracked)),
          ),
        ),
      );
    _countdown = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final remaining = tracked.undoUntil.difference(_now());
      if (remaining <= Duration.zero) {
        // The window closed: "ביטול" would no longer work, so it goes away.
        _stopCountdown();
        _messenger.currentState?.hideCurrentSnackBar();
        return;
      }
      _secondsLeft.value = _wholeSeconds(remaining);
    });
  }

  static int _wholeSeconds(Duration d) => (d.inMilliseconds + 999) ~/ 1000;

  Future<void> _undo(TrackedMark tracked) async {
    _stopCountdown();
    final result = await widget.repository.undoMark(tracked.mark.id);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final slide = tracked.mark.slide;
    if (result is Ok<void> && _confirmedSlide == slide) {
      _confirmTimer?.cancel();
      setState(() => _confirmedSlide = null);
    }
    _showMessage(switch (result) {
      Ok() => l10n.lectureModeUndone(slide),
      Err(error: DomainError(kind: DomainErrorKind.undoExpired)) =>
        l10n.lectureModeUndoExpired(markUndoWindow.inSeconds),
      Err(error: DomainError(kind: DomainErrorKind.notFound)) =>
        l10n.lectureModeUndoGone,
      Err() => l10n.lectureModeUndoFailed,
    });
  }

  void _stopCountdown() {
    _countdown?.cancel();
    _countdown = null;
  }

  void _showMessage(String text) {
    _stopCountdown();
    _messenger.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Takes away an "undo" that no longer belongs on screen.
  void _hideUndo() {
    if (_countdown == null) return;
    _stopCountdown();
    _messenger.currentState?.removeCurrentSnackBar();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: _messenger,
      child: AheadScaffold(
        title: AppLocalizations.of(context).screenLectureMode,
        glow: AheadTone.sage,
        body: _body(context),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lecture = _lecture;
    if (lecture != null) {
      return _ended
          ? _endedView(context, lecture)
          : _liveView(context, lecture);
    }
    return switch (_live) {
      // Ready always starts a lecture (see _onLive); listed for a total switch.
      Loading() || Ready() => const AheadLoadingState(),
      Empty() => AheadEmptyState(
        emoji: '☕',
        title: l10n.lectureModeNoLectureTitle,
        message: l10n.lectureModeNoLectureBody,
      ),
      Failed() => AheadErrorState(onRetry: _retry),
    };
  }

  Widget _liveView(BuildContext context, LiveLecture lecture) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final live = _live;
    final side = EdgeInsetsDirectional.symmetric(horizontal: tokens.spaceMd);
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: context.scrollEnd),
      children: [
        if (live case Ready(:final sync) when sync.isOffline)
          AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        Padding(
          padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceSm)),
          child: LiveLectureHeader(live: lecture),
        ),
        Padding(
          padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceMd)),
          child: SlidePicker(
            key: const ValueKey('lecture-mode.slide-picker'),
            slide: _slide,
            count: lecture.slideCount,
            onChanged: _setSlide,
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: tokens.spaceLg),
          child: Center(
            child: MarkButton(
              key: const ValueKey('lecture-mode.mark-button'),
              slide: _slide,
              confirmedSlide: _confirmedSlide,
              onPressed: () => unawaited(_mark()),
            ),
          ),
        ),
        MarksSection(snapshot: _marks, onRetry: _retryMarks),
        Padding(
          padding: EdgeInsetsDirectional.only(top: tokens.spaceLg),
          child: Center(
            child: AheadSecondaryButton(
              key: const ValueKey('lecture-mode.open-practice'),
              label: l10n.lectureModeOpenPractice,
              onPressed: () => widget.onOpenPractice(lecture.lecture.id),
            ),
          ),
        ),
        Padding(
          padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceLg)),
          child: DemoModeNotice(body: l10n.lectureModeDemoBody),
        ),
      ],
    );
  }

  Widget _endedView(BuildContext context, LiveLecture lecture) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final next = _nextLecture;
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: context.scrollEnd),
      children: [
        AheadEmptyState(
          emoji: '🎓',
          title: l10n.lectureModeEndedTitle,
          message: l10n.lectureModeEndedBody(
            lecture.courseName,
            lecture.lecture.number,
          ),
        ),
        Center(
          child: AheadPrimaryButton(
            key: const ValueKey('lecture-mode.open-practice'),
            label: l10n.lectureModeOpenPractice,
            onPressed: () => widget.onOpenPractice(lecture.lecture.id),
          ),
        ),
        if (next != null)
          Padding(
            padding: EdgeInsetsDirectional.only(top: tokens.spaceSm),
            child: Center(
              child: AheadSecondaryButton(
                label: l10n.lectureModeGoToLiveLecture,
                onPressed: _switchToNext,
              ),
            ),
          ),
        MarksSection(snapshot: _marks, onRetry: _retryMarks),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            tokens.spaceMd,
            tokens.spaceLg,
            tokens.spaceMd,
            0,
          ),
          child: DemoModeNotice(body: l10n.lectureModeDemoBody),
        ),
      ],
    );
  }
}
