import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/router.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_gate.dart';

/// Root widget: Hebrew by default (RTL), Material 3 theme, go_router, and the
/// app's repositories through [AppScope].
class AheadApp extends StatefulWidget {
  const AheadApp({
    this.dependencies,
    this.initialLocation = AppRoutes.myDay,
    this.locale = const Locale('he'),
    super.key,
  });

  /// Every repository the screens use (`AppDependencies.demo()` in Sprint 01),
  /// exposed through [AppScope]. With dependencies the auth gate (M1) is on.
  /// Null runs the bare shell with placeholder screens and no gate (shell
  /// tests).
  final AppDependencies? dependencies;

  /// Start route; tests use it to open a specific screen.
  final String initialLocation;

  /// App locale. Hebrew is the product default.
  final Locale locale;

  @override
  State<AheadApp> createState() => _AheadAppState();
}

class _AheadAppState extends State<AheadApp> {
  /// Re-runs the router's auth redirect on sign-in/sign-out. Owned here so it
  /// is disposed with the app (GoRouter does not dispose refreshListenable).
  AuthStateListenable? _authChanges;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final dependencies = widget.dependencies;
    if (dependencies != null) {
      _authChanges = AuthStateListenable(dependencies.auth);
    }
    _router = createAppRouter(
      initialLocation: widget.initialLocation,
      dependencies: dependencies,
      authChanges: _authChanges,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _authChanges?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      darkTheme: AheadTheme.dark(),
      // The redesigned screens have no dark palette yet, so phones set to
      // dark mode would get light cards with light text. Stay light until a
      // dark palette is designed.
      themeMode: ThemeMode.light,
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
    final dependencies = widget.dependencies;
    if (dependencies == null) {
      return app;
    }
    return AppScope(dependencies: dependencies, child: app);
  }
}
