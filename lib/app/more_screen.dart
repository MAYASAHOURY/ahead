import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/sign_out_tile.dart';

/// The "עוד" tab with real dependencies: S-10 settings and privacy (M3) and
/// sign-out (M1). Settings is 2 taps from My Day (NFR-12).
class MoreScreen extends StatelessWidget {
  const MoreScreen({required this.auth, super.key});

  final AuthRepository auth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenMore)),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(top: 8),
        children: [
          AheadGroup(
            children: [
              AheadListTile(
                leadingIcon: Icons.settings_outlined,
                tone: AheadTone.powder,
                title: l10n.screenSettings,
                onTap: () => context.go(AppRoutes.settings),
              ),
              // M1: after sign-out the auth gate shows S-1.
              SignOutTile(auth: auth),
            ],
          ),
        ],
      ),
    );
  }
}
