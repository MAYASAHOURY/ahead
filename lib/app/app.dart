import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/router.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';
import 'package:ahead/data/app_dependencies.dart';

/// Root widget: Hebrew by default (RTL), Material 3 theme, go_router.
class AheadApp extends StatefulWidget {
  const AheadApp({
    this.initialLocation = AppRoutes.myDay,
    this.locale = const Locale('he'),
    this.dependencies,
    super.key,
  });

  /// Repositories for the real screens (M1+). Null keeps the shell-only
  /// behaviour (no auth gate), which the shell tests use.
  final AppDependencies? dependencies;

  /// Start route; tests use it to open a specific screen.
  final String initialLocation;

  /// App locale. Hebrew is the product default.
  final Locale locale;

  @override
  State<AheadApp> createState() => _AheadAppState();
}

class _AheadAppState extends State<AheadApp> {
  late final GoRouter _router = createAppRouter(
    initialLocation: widget.initialLocation,
    auth: widget.dependencies?.auth,
    connections: widget.dependencies?.connections,
    courses: widget.dependencies?.courses,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      darkTheme: AheadTheme.dark(),
      locale: widget.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}
