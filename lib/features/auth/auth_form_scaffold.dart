import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';

/// Shared layout of the S-1 sign-in and sign-up screens: app bar, the ahead
/// mark over the page glow, and a scrollable centred form (grows at 200% text
/// without clipping).
class AuthFormScaffold extends StatelessWidget {
  const AuthFormScaffold({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AheadScaffold(
      title: title,
      body: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceLg,
          tokens.spaceMd,
          tokens.spaceLg,
          context.scrollEnd,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _BrandMark(),
                SizedBox(height: tokens.spaceLg),
                for (final child in children) ...[
                  child,
                  SizedBox(height: tokens.spaceMd),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The ahead mark: a cloud on a lit tile, like an app icon, with the name
/// under it. Decorative (the screen's title and text say where you are).
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        children: [
          const AheadSurface(
            tone: AheadTone.blush,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF6C9A8), Color(0xFFE79AAE), Color(0xFFB59AE0)],
            ),
            child: SizedBox.square(
              dimension: 88,
              child: Icon(AheadIcons.cloud, size: 46, color: Colors.white),
            ),
          ),
          SizedBox(height: context.tokens.spaceMd),
          Text.rich(
            TextSpan(
              text: AppLocalizations.of(context).appTitle,
              children: [
                TextSpan(
                  text: '.',
                  style: TextStyle(color: context.palette.accent),
                ),
              ],
            ),
            textDirection: TextDirection.ltr,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(letterSpacing: -0.8),
          ),
        ],
      ),
    );
  }
}
