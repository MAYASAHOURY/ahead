import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/auth_error_banner.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/courses/courses_format.dart';
import 'package:ahead/features/courses/courses_strings.dart';

/// Connect Moodle with a personal token and choose which courses to import
/// (FR-2, US-1, PRD M2 US-M2-1/2).
///
/// The token lives only in the text field until it is checked; the field is
/// cleared right after, and the token is never logged, stored or put in a URL.
class ConnectMoodleScreen extends StatefulWidget {
  const ConnectMoodleScreen({
    required this.connections,
    required this.courses,
    required this.onDone,
    super.key,
  });

  final ConnectionsRepository connections;

  /// Read once to pre-select courses that are already imported.
  final CoursesRepository courses;

  /// Called after a successful import.
  final VoidCallback onDone;

  @override
  State<ConnectMoodleScreen> createState() => _ConnectMoodleScreenState();
}

class _ConnectMoodleScreenState extends State<ConnectMoodleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _token = TextEditingController();
  StreamSubscription<Snapshot<List<Course>>>? _mine;
  Set<String> _alreadyImported = const {};

  bool _obscured = true;
  bool _busy = false;
  bool _invalidToken = false;
  String? _error;

  /// Null until a valid token was checked.
  List<MoodleCourseOption>? _options;
  Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _mine = widget.courses.watchMyCourses().listen((snapshot) {
      if (snapshot is Ready<List<Course>>) {
        _alreadyImported = {for (final c in snapshot.data) c.moodleId};
      }
    });
  }

  @override
  void dispose() {
    unawaited(_mine?.cancel());
    _token.dispose();
    super.dispose();
  }

  Future<void> _checkToken() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    final token = _token.text.trim();
    setState(() {
      _busy = true;
      _error = null;
      _invalidToken = false;
    });
    final result = await widget.connections.connectMoodle(token);
    if (!mounted) return;
    _token.clear();
    setState(() {
      _busy = false;
      switch (result) {
        case Ok(:final value):
          _options = value;
          _selected = {
            for (final o in value)
              if (_alreadyImported.contains(o.moodleId)) o.moodleId,
          };
        case Err(:final error):
          _invalidToken = error.kind == DomainErrorKind.invalidMoodleToken;
          _error = coursesErrorText(error.kind);
      }
    });
  }

  Future<void> _import() async {
    if (_busy || _selected.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final options = _options ?? const [];
    final ids = [
      for (final o in options)
        if (_selected.contains(o.moodleId)) o.moodleId,
    ];
    final result = await widget.connections.importCourses(ids);
    if (!mounted) return;
    switch (result) {
      case Ok():
        setState(() => _busy = false);
        widget.onDone();
      case Err(:final error):
        setState(() {
          _busy = false;
          _error = coursesErrorText(error.kind);
          if (error.kind == DomainErrorKind.invalidMoodleToken) {
            // The token stopped working: start over from the token field.
            _options = null;
            _invalidToken = true;
          }
        });
    }
  }

  void _startOver() => setState(() {
    _options = null;
    _error = null;
    _invalidToken = false;
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final options = _options;
    final Widget body;
    if (options == null) {
      body = _tokenStep(context);
    } else if (options.isEmpty) {
      body = _noCoursesStep();
    } else {
      body = _chooseStep(context, options);
    }
    return Scaffold(
      appBar: AppBar(title: const Text(CoursesStrings.connectTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsetsDirectional.all(tokens.spaceMd),
          children: [
            if (_busy) const LinearProgressIndicator(),
            const DemoModeNotice(body: CoursesStrings.demoBody),
            SizedBox(height: tokens.spaceMd),
            if (_error case final error?) ...[
              AuthErrorBanner(message: error),
              if (_invalidToken)
                Padding(
                  padding: EdgeInsetsDirectional.only(top: tokens.spaceXs),
                  child: const Text(CoursesStrings.tokenInvalidHelp),
                ),
              SizedBox(height: tokens.spaceMd),
            ],
            body,
          ],
        ),
      ),
    );
  }

  Widget _tokenStep(BuildContext context) {
    final tokens = context.tokens;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(CoursesStrings.connectIntro),
          SizedBox(height: tokens.spaceMd),
          TextFormField(
            controller: _token,
            obscureText: _obscured,
            enableSuggestions: false,
            autocorrect: false,
            enableIMEPersonalizedLearning: false,
            keyboardType: TextInputType.visiblePassword,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _checkToken(),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? CoursesStrings.tokenRequired
                : null,
            decoration: InputDecoration(
              labelText: CoursesStrings.tokenLabel,
              errorMaxLines: 2,
              suffixIcon: IconButton(
                icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
                tooltip: _obscured
                    ? CoursesStrings.showToken
                    : CoursesStrings.hideToken,
                onPressed: () => setState(() => _obscured = !_obscured),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          const ExpansionTile(
            tilePadding: EdgeInsetsDirectional.zero,
            leading: Icon(Icons.help_outline),
            title: Text(CoursesStrings.helpTitle),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(CoursesStrings.helpSteps)],
          ),
          SizedBox(height: tokens.spaceMd),
          AheadPrimaryButton(
            label: _busy
                ? CoursesStrings.checkingToken
                : CoursesStrings.checkToken,
            icon: Icons.link,
            onPressed: _busy ? null : _checkToken,
          ),
        ],
      ),
    );
  }

  Widget _noCoursesStep() => AheadEmptyState(
    icon: Icons.school_outlined,
    title: CoursesStrings.noActiveCourses,
    message: CoursesStrings.noActiveCoursesHelp,
    actionLabel: CoursesStrings.tryAgain,
    onAction: _startOver,
  );

  Widget _chooseStep(BuildContext context, List<MoodleCourseOption> options) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AheadSectionHeader(title: CoursesStrings.chooseTitle),
        const Text(CoursesStrings.chooseHelp),
        SizedBox(height: tokens.spaceSm),
        for (final o in options)
          CheckboxListTile(
            value: _selected.contains(o.moodleId),
            title: Text(o.name),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: _busy
                ? null
                : (checked) => setState(() {
                    checked == true
                        ? _selected.add(o.moodleId)
                        : _selected.remove(o.moodleId);
                  }),
          ),
        SizedBox(height: tokens.spaceSm),
        Semantics(
          liveRegion: true,
          child: Text(
            CoursesStrings.selectedCount(_selected.length),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        AheadPrimaryButton(
          label: _busy ? CoursesStrings.importing : CoursesStrings.importAction,
          icon: Icons.download_done,
          onPressed: (_busy || _selected.isEmpty) ? null : _import,
        ),
      ],
    );
  }
}
