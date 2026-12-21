import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/auth_error_banner.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';

/// Delete all data (FR-17, US-7, PRD M3 US-M3-3). The button stays disabled
/// until the student types the confirmation word ("מחק") exactly.
class DeleteDataScreen extends StatefulWidget {
  const DeleteDataScreen({
    required this.settings,
    required this.onDeleted,
    super.key,
  });

  final SettingsRepository settings;

  /// Called after a successful deletion (the auth gate also redirects).
  final VoidCallback onDeleted;

  @override
  State<DeleteDataScreen> createState() => _DeleteDataScreenState();
}

class _DeleteDataScreenState extends State<DeleteDataScreen> {
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _confirm.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  bool _confirmed(AppLocalizations l10n) =>
      _confirm.text.trim() == l10n.settingsDeleteWord;

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    if (_busy || !_confirmed(l10n)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await widget.settings.deleteAllData();
    if (!mounted) return;
    switch (result) {
      case Ok():
        setState(() => _busy = false);
        widget.onDeleted();
      case Err(:final error):
        setState(() {
          _busy = false;
          _error = error.kind == DomainErrorKind.network
              ? l10n.settingsDeleteOffline
              : l10n.settingsDeleteFailed;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return AheadScaffold(
      title: l10n.settingsDeleteAll,
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceMd,
          tokens.spaceSm,
          tokens.spaceMd,
          context.scrollEnd,
        ),
        children: [
          if (_busy) const LinearProgressIndicator(),
          DemoModeNotice(body: l10n.settingsDeleteDemoBody),
          SizedBox(height: tokens.spaceMd),
          if (_error case final error?) ...[
            AuthErrorBanner(message: error),
            SizedBox(height: tokens.spaceMd),
          ],
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceSm,
            ),
            child: Text(
              l10n.settingsDeleteExplain,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          TextField(
            controller: _confirm,
            enabled: !_busy,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _delete(),
            decoration: InputDecoration(
              labelText: l10n.settingsDeleteConfirmLabel(
                l10n.settingsDeleteWord,
              ),
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          AheadPrimaryButton(
            label: _busy ? l10n.settingsDeleting : l10n.settingsDeleteAction,
            icon: AheadIcons.delete,
            destructive: true,
            onPressed: (_busy || !_confirmed(l10n)) ? null : _delete,
          ),
        ],
      ),
    );
  }
}
