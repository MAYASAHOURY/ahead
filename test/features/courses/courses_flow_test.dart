import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_strings.dart';
import 'package:ahead/features/courses/courses_strings.dart';

import '../auth/auth_test_helpers.dart';

/// Integrated app: sign up → קורסים → connect Moodle → import → course page.
void main() {
  testWidgets('M2 end to end in the demo app', (tester) async {
    final deps = AppDependencies.demo(latency: Duration.zero);
    await tester.pumpWidget(AheadApp(dependencies: deps));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text(AuthStrings.goToSignUp));
    await tester.pumpAndSettle();
    await enter(tester, AuthStrings.nameLabel, 'נועה');
    await enter(tester, AuthStrings.emailLabel, testEmail);
    await enter(tester, AuthStrings.passwordLabel, testPassword);
    await enter(tester, AuthStrings.confirmPasswordLabel, testPassword);
    await tapVisible(tester, primaryButton(AuthStrings.signUpAction));
    await tester.pumpAndSettle();

    await tester.tap(find.text('קורסים').last);
    await tester.pumpAndSettle();
    expect(find.text(CoursesStrings.notConnectedTitle), findsOneWidget);

    await tapVisible(tester, find.text(CoursesStrings.connectAction));
    await tester.pumpAndSettle();
    await enter(tester, CoursesStrings.tokenLabel, 'noa-ok');
    await tapVisible(tester, primaryButton(CoursesStrings.checkToken));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('מבני נתונים'));
    await tapVisible(tester, find.text('מערכות הפעלה'));
    await tapVisible(tester, primaryButton(CoursesStrings.importAction));
    await tester.pumpAndSettle();

    expect(find.text(CoursesStrings.myCoursesTitle), findsOneWidget);
    await tapVisible(tester, find.text('מבני נתונים'));
    await tester.pumpAndSettle();
    expect(
      find.text(CoursesStrings.lectureTitle(6, 'רקורסיה')),
      findsOneWidget,
    );
    expect(find.text('מטלה 2'), findsOneWidget);
  });
}
