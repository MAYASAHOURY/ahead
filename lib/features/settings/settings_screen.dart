import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/sign_out_tile.dart';
import 'package:ahead/features/courses/courses_format.dart';

/// S-10 "הגדרות ופרטיות" (FR-15, FR-3, FR-17, US-7, PRD M3).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.settings,
    required this.connections,
    required this.auth,
    required this.onConnectMoodle,
    required this.onDeleteData,
    super.key,
  });

  final SettingsRepository settings;
  final ConnectionsRepository connections;
  final AuthRepository auth;
  final VoidCallback onConnectMoodle;
  final VoidCallback onDeleteData;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Stream<Snapshot<UserSettings>> _settings = widget.settings
      .watchSettings();
  late final Stream<Snapshot<List<Connection>>> _connections = widget
      .connections
      .watchConnections();

  /// Shown while a change is being saved; null shows the stored value.
  UserSettings? _pending;
  bool _disconnecting = false;

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(UserSettings next) async {
    if (_pending != null) return;
    setState(() => _pending = next);
    final result = await widget.settings.updateSettings(next);
    if (!mounted) return;
    setState(() => _pending = null);
    if (result is Err<void>) {
      _showError(AppLocalizations.of(context).settingsSaveFailed);
    }
  }

  Future<void> _disconnectMoodle() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsDisconnectTitle),
        content: Text(l10n.settingsDisconnectBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.settingsDisconnect),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _disconnecting = true);
    final result = await widget.connections.disconnect(ConnectionType.moodle);
    if (!mounted) return;
    setState(() => _disconnecting = false);
    if (result is Err<void>) _showError(l10n.settingsDisconnectFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsetsDirectional.only(bottom: tokens.spaceLg),
          children: [
            AheadSectionHeader(
              emoji: '🔔',
              title: l10n.settingsNotificationsHeader,
            ),
            StreamBuilder<Snapshot<UserSettings>>(
              stream: _settings,
              builder: (context, snap) =>
                  switch (snap.data ?? const Loading<UserSettings>()) {
                    Loading() => const AheadLoadingState(),
                    Ready(:final data) => _switches(context, _pending ?? data),
                    Empty() || Failed() => AheadErrorState(
                      onRetry: () => setState(
                        () => _settings = widget.settings.watchSettings(),
                      ),
                    ),
                  },
            ),
            AheadSectionHeader(title: l10n.settingsConnectionsHeader),
            StreamBuilder<Snapshot<List<Connection>>>(
              stream: _connections,
              builder: (context, snap) {
                final snapshot = snap.data;
                final moodle = snapshot is Ready<List<Connection>>
                    ? snapshot.data
                          .where((c) => c.type == ConnectionType.moodle)
                          .firstOrNull
                    : null;
                return _moodleRow(context, moodle);
              },
            ),
            AheadSectionHeader(emoji: '🔐', title: l10n.settingsAccountHeader),
            AheadGroup(
              children: [
                SignOutTile(auth: widget.auth),
                AheadListTile(
                  leadingIcon: Icons.delete_forever_outlined,
                  tone: AheadTone.blush,
                  title: l10n.settingsDeleteAll,
                  subtitle: l10n.settingsDeleteAllSubtitle,
                  onTap: widget.onDeleteData,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _switches(BuildContext context, UserSettings s) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final saving = _pending != null;
    Widget tile(String title, String help, bool value, UserSettings next) =>
        SwitchListTile(
          title: Text(title),
          subtitle: Text(help),
          value: value,
          onChanged: saving ? null : (_) => _save(next),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AheadGroup(
          children: [
            tile(
              l10n.settingsNotifyAssignments,
              l10n.settingsNotifyAssignmentsHelp,
              s.notifyAssignments,
              s.copyWith(notifyAssignments: !s.notifyAssignments),
            ),
            tile(
              l10n.settingsNotifySummaryReady,
              l10n.settingsNotifySummaryReadyHelp,
              s.notifySummaryReady,
              s.copyWith(notifySummaryReady: !s.notifySummaryReady),
            ),
            tile(
              l10n.settingsNotifyMoodleChanges,
              l10n.settingsNotifyMoodleChangesHelp,
              s.notifyMoodleChanges,
              s.copyWith(notifyMoodleChanges: !s.notifyMoodleChanges),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: tokens.spaceMd + 4,
            vertical: tokens.spaceSm,
          ),
          child: Text(
            l10n.settingsNotificationsNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _moodleRow(BuildContext context, Connection? moodle) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final connected = moodle?.status == ConnectionStatus.connected;
    final lastSync = moodle?.lastSync;
    final status = !connected
        ? l10n.settingsNotConnected
        : l10n.settingsConnectedSince(
            lastSync == null ? '—' : formatDateTime(context, lastSync),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AheadGroup(
          children: [
            AheadListTile(
              leadingIcon: connected ? Icons.link : Icons.link_off,
              tone: connected ? AheadTone.powder : AheadTone.neutral,
              title: l10n.settingsMoodle,
              subtitle: status,
            ),
          ],
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            tokens.spaceMd,
            tokens.spaceSm,
            tokens.spaceMd,
            0,
          ),
          child: connected
              ? AheadSecondaryButton(
                  label: l10n.settingsDisconnect,
                  icon: Icons.link_off,
                  onPressed: _disconnecting ? null : _disconnectMoodle,
                )
              : AheadSecondaryButton(
                  label: l10n.settingsConnectMoodle,
                  icon: Icons.link,
                  onPressed: widget.onConnectMoodle,
                ),
        ),
      ],
    );
  }
}
