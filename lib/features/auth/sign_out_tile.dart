import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// "יציאה מהחשבון" row for the More tab (PRD M1 US-M1-3). After sign-out the
/// auth gate shows the sign-in screen.
class SignOutTile extends StatelessWidget {
  const SignOutTile({required this.auth, super.key});

  final AuthRepository auth;

  @override
  Widget build(BuildContext context) => AheadListTile(
    leadingIcon: AheadIcons.signOut,
    title: AppLocalizations.of(context).authSignOut,
    onTap: () => unawaited(auth.signOut()),
  );
}
