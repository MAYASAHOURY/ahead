import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/domain/domain.dart';

import '../fakes/fakes.dart';
import '../helpers/pump_he.dart';

final AppLocalizations _he = lookupAppLocalizations(const Locale('he'));

/// Fictional test account (example.com, test-only password).
const _email = 'noa@example.com';
const _password = 'Ahead2026x';
const _noa = AppUser(id: 'u-noa', email: _email, name: 'נועה');

/// Demo dependencies with a chosen [auth] (signed in or out).
AppDependencies _depsWith(AuthRepository auth) {
  final demo = AppDependencies.demo(latency: Duration.zero);
  return AppDependencies(
    auth: auth,
    connections: demo.connections,
    courses: demo.courses,
    myDay: demo.myDay,
    lectures: demo.lectures,
    assignments: demo.assignments,
    settings: demo.settings,
  );
}

FakeAuthRepository _signedOut() =>
    FakeAuthRepository(accounts: {_email: (password: _password, user: _noa)});

FakeAuthRepository _signedIn() => FakeAuthRepository(signedInAs: _noa);

Future<void> _pumpApp(
  WidgetTester tester,
  AppDependencies deps, {
  String initialLocation = AppRoutes.myDay,
}) async {
  usePhoneView(tester);
  await tester.pumpWidget(
    AheadApp(dependencies: deps, initialLocation: initialLocation),
  );
  await tester.pumpAndSettle();
}

Finder _screenTitle(String title) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(title));

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// Counts live `authStateChanges` subscriptions, to prove the app releases
/// its auth listener when it is disposed.
class _CountingAuth implements AuthRepository {
  _CountingAuth(this._inner);

  final AuthRepository _inner;
  int liveSubscriptions = 0;

  @override
  Stream<AppUser?> authStateChanges() {
    StreamSubscription<AppUser?>? inner;
    late final StreamController<AppUser?> controller;
    controller = StreamController<AppUser?>(
      onListen: () {
        liveSubscriptions++;
        inner = _inner.authStateChanges().listen(controller.add);
      },
      onCancel: () async {
        liveSubscriptions--;
        await inner?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  AppUser? get currentUser => _inner.currentUser;

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) => _inner.signInWithEmail(email: email, password: password);

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) => _inner.signUpWithEmail(name: name, email: email, password: password);

  @override
  Future<Result<AppUser>> signInWithGoogle() => _inner.signInWithGoogle();

  @override
  Future<void> signOut() => _inner.signOut();
}

void main() {
  group('AppScope', () {
    testWidgets('exposes the same AppDependencies to every screen', (
      tester,
    ) async {
      final deps = _depsWith(_signedIn());
      await _pumpApp(tester, deps);

      final home = tester.element(find.byType(NavigationBar));
      expect(identical(AppScope.of(home), deps), isTrue);

      await tester.tap(_tab(_he.navMore));
      await tester.pumpAndSettle();
      final more = tester.element(_screenTitle(_he.screenMore));
      expect(identical(AppScope.of(more), deps), isTrue);
    });

    testWidgets('of() throws a helpful error without an AppScope', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      );
      expect(AppScope.maybeOf(context), isNull);
      expect(() => AppScope.of(context), throwsFlutterError);
    });

    testWidgets('bare shell (no dependencies) has no AppScope and no gate', (
      tester,
    ) async {
      usePhoneView(tester);
      await tester.pumpWidget(const AheadApp());
      await tester.pumpAndSettle();

      final home = tester.element(find.byType(NavigationBar));
      expect(AppScope.maybeOf(home), isNull);
      expect(_screenTitle(_he.screenMyDay), findsOneWidget);
    });
  });

  group('auth gate in the router (M1)', () {
    testWidgets('signed out: the app opens on sign-in, without the tabs', (
      tester,
    ) async {
      await _pumpApp(tester, _depsWith(_signedOut()));

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text(_he.authSignInTitle), findsWidgets);
    });

    testWidgets('signed out: a deep link to a tab is redirected to sign-in', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        _depsWith(_signedOut()),
        initialLocation: AppRoutes.calendar,
      );

      expect(find.byType(NavigationBar), findsNothing);
      expect(_screenTitle(_he.screenCalendar), findsNothing);
      expect(find.text(_he.authSignInTitle), findsWidgets);
    });

    testWidgets('signed in: the app opens on My Day', (tester) async {
      await _pumpApp(tester, _depsWith(_signedIn()));

      expect(_screenTitle(_he.screenMyDay), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('signed in: the sign-in route redirects to My Day', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        _depsWith(_signedIn()),
        initialLocation: AppRoutes.signIn,
      );

      expect(_screenTitle(_he.screenMyDay), findsOneWidget);
    });

    testWidgets('signing in re-runs the redirect and lands on My Day', (
      tester,
    ) async {
      final auth = _signedOut();
      await _pumpApp(tester, _depsWith(auth));
      expect(find.byType(NavigationBar), findsNothing);

      // The fake's latency is a timer: in a widget test it only completes
      // while the tester pumps, so start the call, pump, then await it.
      final result = auth.signInWithEmail(email: _email, password: _password);
      await tester.pumpAndSettle();
      expect(await result, isA<Ok<AppUser>>());

      expect(_screenTitle(_he.screenMyDay), findsOneWidget);
    });

    testWidgets('More tab: sign-out replaces the sign-in shortcut', (
      tester,
    ) async {
      await _pumpApp(tester, _depsWith(_signedIn()));
      await tester.tap(_tab(_he.navMore));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, _he.authSignOut), findsOneWidget);
      expect(find.widgetWithText(ListTile, _he.screenSignIn), findsNothing);
    });

    testWidgets('signing out from the More tab returns to sign-in', (
      tester,
    ) async {
      await _pumpApp(tester, _depsWith(_signedIn()));
      await tester.tap(_tab(_he.navMore));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ListTile, _he.authSignOut));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text(_he.authSignInTitle), findsWidgets);
    });

    testWidgets('the auth listener is released when the app is disposed', (
      tester,
    ) async {
      final auth = _CountingAuth(_signedIn());
      await _pumpApp(tester, _depsWith(auth));
      expect(auth.liveSubscriptions, 1);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(auth.liveSubscriptions, 0);
    });

    testWidgets('More tab with sign-out meets accessibility guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(
        tester,
        _depsWith(_signedIn()),
        initialLocation: AppRoutes.more,
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
