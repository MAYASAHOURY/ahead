import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';

/// Shared layout of the S-1 sign-in and sign-up screens: app bar, the ahead
/// wordmark over two soft decorative shapes, and a scrollable centred form
/// (grows at 200% text without clipping).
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
    final palette = context.palette;
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(title), backgroundColor: Colors.transparent),
      body: Stack(
        children: [
          // Decorative shapes; painted once, never read by screen readers.
          PositionedDirectional(
            top: -60,
            end: -80,
            child: _Blob(size: 240, color: palette.blush),
          ),
          PositionedDirectional(
            top: 190,
            start: -56,
            child: _Blob(size: 120, color: palette.butter),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(
                tokens.spaceLg,
                tokens.spaceSm,
                tokens.spaceLg,
                tokens.spaceLg,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ExcludeSemantics(
                        child: Text.rich(
                          TextSpan(
                            text: AppLocalizations.of(context).appTitle,
                            children: [
                              TextSpan(
                                text: '.',
                                style: TextStyle(color: palette.onBlush),
                              ),
                              // Brand accent; the whole wordmark is decorative.
                              const TextSpan(
                                text: ' ☁️',
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontVariations: [],
                                ),
                              ),
                            ],
                          ),
                          textDirection: TextDirection.ltr,
                          // Latin wordmark, aligned to the reading start.
                          textAlign:
                              Directionality.of(context) == TextDirection.rtl
                              ? TextAlign.right
                              : TextAlign.left,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontVariations: const [FontVariation.weight(800)],
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),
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
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ),
  );
}
