import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/auth_error_banner.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/courses/courses_format.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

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
          _error = coursesErrorText(AppLocalizations.of(context), error.kind);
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
          _error = coursesErrorText(AppLocalizations.of(context), error.kind);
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
    return AheadScaffold(
      title: AppLocalizations.of(context).coursesConnectTitle,
      glow: AheadTone.powder,
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceMd,
          tokens.spaceSm,
          tokens.spaceMd,
          context.scrollEnd,
        ),
        children: [
          if (_busy) const LinearProgressIndicator(),
          DemoModeNotice(
            body: AppLocalizations.of(
              context,
            ).coursesDemoBody('\u2066noa-ok\u2069', '\u2066noa-empty\u2069'),
          ),
          SizedBox(height: tokens.spaceMd),
          if (_error case final error?) ...[
            AuthErrorBanner(message: error),
            if (_invalidToken)
              Padding(
                padding: EdgeInsetsDirectional.only(top: tokens.spaceXs),
                child: Text(
                  AppLocalizations.of(context).coursesTokenInvalidHelp,
                ),
              ),
            SizedBox(height: tokens.spaceMd),
          ],
          body,
        ],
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
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceSm,
            ),
            child: Text(
              AppLocalizations.of(context).coursesConnectIntro,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          TextFormField(
            controller: _token,
            obscureText: _obscured,
            enableSuggestions: false,
            autocorrect: false,
            enableIMEPersonalizedLearning: false,
            // Chrome ignores autocomplete="off" on hidden fields and fills in
            // the saved account password; "new-password" stops it. On phones
            // the token is kept out of the password manager altogether.
            autofillHints: kIsWeb ? const [AutofillHints.newPassword] : null,
            keyboardType: TextInputType.visiblePassword,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _checkToken(),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? AppLocalizations.of(context).coursesTokenRequired
                : null,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).coursesTokenLabel,
              errorMaxLines: 2,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscured ? AheadIcons.show : AheadIcons.hide,
                  size: 22,
                ),
                tooltip: _obscured
                    ? AppLocalizations.of(context).coursesShowToken
                    : AppLocalizations.of(context).coursesHideToken,
                onPressed: () => setState(() => _obscured = !_obscured),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          AheadGroup(
            margin: EdgeInsetsDirectional.zero,
            children: [
              ExpansionTile(
                tilePadding: EdgeInsetsDirectional.symmetric(
                  horizontal: tokens.spaceMd,
                ),
                childrenPadding: EdgeInsetsDirectional.fromSTEB(
                  tokens.spaceMd,
                  0,
                  tokens.spaceMd,
                  tokens.spaceMd,
                ),
                leading: const AheadIconTile(
                  icon: AheadIcons.help,
                  tone: AheadTone.powder,
                ),
                title: Text(AppLocalizations.of(context).coursesHelpTitle),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(AppLocalizations.of(context).coursesHelpSteps)],
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          AheadPrimaryButton(
            label: _busy
                ? AppLocalizations.of(context).coursesCheckingToken
                : AppLocalizations.of(context).coursesCheckToken,
            icon: AheadIcons.link,
            onPressed: _busy ? null : _checkToken,
          ),
        ],
      ),
    );
  }

  Widget _noCoursesStep() => AheadEmptyState(
    icon: AheadIcons.courses,
    title: AppLocalizations.of(context).coursesNoActiveCourses,
    message: AppLocalizations.of(context).coursesNoActiveCoursesHelp,
    actionLabel: AppLocalizations.of(context).coursesTryAgain,
    onAction: _startOver,
  );

  Widget _chooseStep(BuildContext context, List<MoodleCourseOption> options) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spaceSm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: tokens.spaceSm),
              Semantics(
                header: true,
                child: Text(
                  AppLocalizations.of(context).coursesChooseTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              SizedBox(height: tokens.spaceXs),
              Text(AppLocalizations.of(context).coursesChooseHelp),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceMd),
        AheadGroup(
          margin: EdgeInsetsDirectional.zero,
          children: [
            for (final o in options)
              CheckboxListTile(
                checkboxScaleFactor: 1.3,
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
          ],
        ),
        SizedBox(height: tokens.spaceMd),
        Semantics(
          liveRegion: true,
          child: Text(
            AppLocalizations.of(context).coursesSelectedCount(_selected.length),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        AheadPrimaryButton(
          label: _busy
              ? AppLocalizations.of(context).coursesImporting
              : AppLocalizations.of(context).coursesImportAction,
          icon: AheadIcons.confirm,
          onPressed: (_busy || _selected.isEmpty) ? null : _import,
        ),
      ],
    );
  }
}
