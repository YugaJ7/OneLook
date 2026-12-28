import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/controllers/auth/sign_up_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/utils/password_rules.dart';
import 'package:onelook/routes/account_routes.dart';
import 'package:onelook/screens/account/logout_button.dart';
import 'package:onelook/screens/auth/sign_up.dart';

import '../support/fakes.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() {
    setUpTestApp();
    auth = FakeAuthRepository();
    Get.put<AuthRepository>(auth, permanent: true);
    Get.put<UserController>(FakeUserController()..name.value = 'Asha',
        permanent: true);
  });
  tearDown(Get.reset);

  Future<void> open(WidgetTester tester, String route,
      {Size size = const Size(400, 900)}) async {
    useScreenSize(tester, size);
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/navbar',
      getPages: [
        GetPage(
            name: '/navbar', page: () => const Scaffold(body: LogoutButton())),
        GetPage(name: '/login', page: () => const Text('LOGIN')),
        GetPage(name: '/changes_saved', page: () => const Text('SAVED')),
        ...accountRoutes,
      ],
    ));
    if (route != '/navbar') Get.toNamed(route);
    await tester.pumpAndSettle();
  }

  // Lets the snackbar go away.
  Future<void> settle(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(seconds: 7));

  testWidgets('changes the name', (tester) async {
    await open(tester, '/personal_data');
    expect(find.text('me@example.com'), findsOneWidget);
    await tester.tap(find.text('Asha'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' Asha Rao ');
    await tester.tap(find.text('Confirm changes'));
    await tester.pumpAndSettle();
    expect(auth.changes, ['name Asha Rao']);
    expect(find.text('SAVED'), findsOneWidget);
  });

  testWidgets('a new e-mail address needs the password', (tester) async {
    await open(tester, '/edit_email');
    await tester.enterText(find.byType(TextField).first, 'new@example.com');
    await tester.tap(find.text('Confirm changes'));
    await settle(tester);
    expect(auth.changes, isEmpty);

    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.text('Confirm changes'));
    await tester.pump(const Duration(seconds: 1));
    expect(auth.changes, ['email new@example.com secret']);
    expect(find.text('Check your inbox'), findsOneWidget);
    await settle(tester);
    expect(find.byType(LogoutButton), findsOneWidget);
  });

  testWidgets('a new password must meet the rules', (tester) async {
    await open(tester, '/change_password');
    await tester.enterText(find.byType(TextField).first, 'old');
    await tester.enterText(find.byType(TextField).last, 'weak');
    await tester.tap(find.text('Confirm password'));
    await settle(tester);
    expect(auth.changes, isEmpty);

    await tester.enterText(find.byType(TextField).last, 'Stronger1');
    await tester.tap(find.text('Confirm password'));
    await tester.pumpAndSettle();
    expect(auth.changes, ['password old Stronger1']);
    expect(find.text('Your password has\nbeen changed'), findsOneWidget);
  });

  testWidgets('a wrong current password keeps the form open', (tester) async {
    auth.error = Exception('Incorrect password.');
    await open(tester, '/change_password');
    await tester.enterText(find.byType(TextField).first, 'nope');
    await tester.enterText(find.byType(TextField).last, 'Stronger1');
    await tester.tap(find.text('Confirm password'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Incorrect password.'), findsOneWidget);
    await settle(tester);
    expect(find.text('Confirm password'), findsOneWidget);
  });

  testWidgets('logging out leads to the login screen', (tester) async {
    await open(tester, '/navbar');
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(auth.changes, ['logout']);
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('the password rules react while typing', (tester) async {
    useScreenSize(tester, const Size(400, 900));
    Get.put(SignUpController());
    await tester.pumpWidget(GetMaterialApp(home: SignUpScreen()));
    int met() => tester
        .widgetList<AppIcon>(find.byType(AppIcon))
        .where((icon) => icon.name == 'check')
        .length;
    expect(met(), 0);
    await tester.enterText(find.byType(TextField).last, 'abcdefgh1');
    await tester.pump();
    expect(met(), 2);
  });

  test('password rules', () {
    expect(PasswordRule.allMetBy('Abcdefg1'), isTrue);
    expect(PasswordRule.allMetBy('Abcdefg-'), isTrue);
    expect(PasswordRule.allMetBy('Abcdefgh'), isFalse);
    expect(PasswordRule.allMetBy('abcdefg1'), isFalse);
    expect(PasswordRule.allMetBy('Abcde1'), isFalse);
  });

  for (final route in [
    '/personal_data',
    '/edit_name',
    '/edit_email',
    '/change_password',
    '/password_changed'
  ]) {
    testWidgets('$route fits a small phone', (tester) async {
      await open(tester, route, size: const Size(320, 480));
      expect(tester.takeException(), isNull);
    });
  }
}
