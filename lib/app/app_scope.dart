import 'package:flutter/widgets.dart';

import 'package:ahead/data/app_dependencies.dart';

/// Exposes the app's [AppDependencies] (every repository) to all screens.
///
/// Created once by `AheadApp` above the router, so every route can read it:
/// ```dart
/// final deps = AppScope.of(context);
/// final stream = deps.myDay.watchMyDay();
/// ```
/// Screens depend only on the `lib/domain` interfaces exposed here, so the
/// Firebase implementations can later replace the demo fakes without any
/// screen changing (Sprint 01 plan §3, decision 3).
class AppScope extends InheritedWidget {
  const AppScope({required this.dependencies, required super.child, super.key});

  final AppDependencies dependencies;

  /// The dependencies of the nearest [AppScope]. Throws if there is none.
  static AppDependencies of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError(
        'AppScope.of() called with a context that has no AppScope above it.\n'
        'Wrap the app (AheadApp does this when given dependencies) or, in a '
        'widget test, the tested widget in AppScope(dependencies: …).',
      );
    }
    return scope;
  }

  /// The dependencies of the nearest [AppScope], or null (e.g. shell-only
  /// tests that run without repositories).
  static AppDependencies? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()?.dependencies;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      !identical(dependencies, oldWidget.dependencies);
}
