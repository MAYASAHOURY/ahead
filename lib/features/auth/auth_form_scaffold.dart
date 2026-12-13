import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// Shared layout of the S-1 sign-in and sign-up screens: app bar, scrollable
/// centred form (grows at 200% text without clipping).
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
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(tokens.spaceLg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
    );
  }
}
