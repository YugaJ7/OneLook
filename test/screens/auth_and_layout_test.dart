import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/controllers/auth/forgot_controller.dart';
import 'package:onelook/controllers/auth/login_controller.dart';
import 'package:onelook/controllers/auth/onboarding_controller.dart';
import 'package:onelook/controllers/auth/sign_up_controller.dart';
import 'package:onelook/controllers/home/home.dart';
import 'package:onelook/controllers/home/navbar_controller.dart';
import 'package:onelook/controllers/notifications/inbox_controller.dart';
import 'package:onelook/controllers/tracker_controller.dart';
import 'package:onelook/controllers/user_controller.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/screens/auth/forgot.dart';
import 'package:onelook/screens/auth/login.dart';
import 'package:onelook/screens/auth/onboarding.dart';
import 'package:onelook/screens/auth/sign_up.dart';
import 'package:onelook/screens/home/home.dart';

import '../support/fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeUserController user;

  setUp(() {
    setUpTestApp();
    auth = FakeAuthRepository();
    user = FakeUserController();
    Get.put<AuthRepository>(auth, permanent: true);
    Get.put<UserController>(user, permanent: true);
  });
  tearDown(Get.reset);

  group('forgot password', () {
    Future<void> submit(WidgetTester tester, String email) async {
      await tester.pumpWidget(GetMaterialApp(
        initialRoute: '/forgot',
        getPages: [
          GetPage(
              name: '/forgot',
              page: () => ForgotScreen(),
              binding:
                  BindingsBuilder(() => Get.lazyPut(() => ForgotController()))),
          GetPage(name: '/confirm', page: () => const ConfirmScreen()),
          GetPage(name: '/login', page: () => const Text('LOGIN')),
        ],
      ));
      await tester.enterText(find.byType(TextField), email);
      await tester.tap(find.text('Confirm e-mail'));
      await tester.pumpAndSettle(const Duration(seconds: 3));
    }

    testWidgets('sends the email and leads back to login', (tester) async {
      await submit(tester, ' me@example.com ');
      expect(auth.resetEmails, ['me@example.com']);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('LOGIN'), findsOneWidget);
    });

    testWidgets('stays on the screen when sending fails', (tester) async {
      auth.error = Exception('Invalid email format.');
      await submit(tester, 'nope');
      expect(find.byType(ForgotScreen), findsOneWidget);
    });
  });

  testWidgets('going back while the reset email is sending is respected',
      (tester) async {
    auth.delay = const Duration(seconds: 5);
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => const Text('LOGIN')),
        GetPage(
            name: '/forgot',
            page: () => ForgotScreen(),
            binding:
                BindingsBuilder(() => Get.lazyPut(() => ForgotController()))),
        GetPage(name: '/confirm', page: () => const ConfirmScreen()),
      ],
    ));
    Get.toNamed('/forgot');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'me@example.com');
    await tester.tap(find.text('Confirm e-mail'));
    await tester.pump();
    Get.back();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(auth.resetEmails, hasLength(1));
    expect(find.text('LOGIN'), findsOneWidget);
  });

  group('fits', () {
    final screens = <String, Widget Function()>{
      'onboarding': () {
        Get.put(OnboardingController());
        return OnboardingScreen();
      },
      'login': () {
        Get.put(LoginController());
        return LoginScreen();
      },
      'sign up': () {
        Get.put(SignUpController());
        return SignUpScreen();
      },
      'forgot': () {
        Get.put(ForgotController());
        return ForgotScreen();
      },
      'confirm': () => const ConfirmScreen(),
      'home': () {
        final stores = FakeStores()
          ..supplements.put('a', supplement())
          ..activities.put('b', activity())
          ..goals.put('c', goal());
        Get.put(stores.tracker()).start();
        Get.put(NavbarController());
        Get.put(InboxController());
        Get.put(HomeScreenController());
        return HomeScreen();
      },
    };

    for (final MapEntry(key: name, value: build) in screens.entries) {
      for (final size in const [Size(360, 640), Size(412, 915)]) {
        testWidgets('$name on ${size.width}x${size.height}', (tester) async {
          useScreenSize(tester, size);
          await tester.pumpWidget(GetMaterialApp(home: build()));
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull);
          if (name == 'home') Get.find<TrackerController>().stop();
        });
      }
    }

    testWidgets('sign up above the keyboard', (tester) async {
      useScreenSize(tester, const Size(360, 640));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpWidget(GetMaterialApp(home: screens['sign up']!()));
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Between the status bar and the keyboard.
      expect(tester.getRect(find.byType(SingleChildScrollView)),
          const Rect.fromLTRB(0, 24, 360, 340));
    });
  });

  testWidgets('greeting updates when the name arrives', (tester) async {
    Get.put(FakeStores().tracker());
    Get.put(InboxController());
    Get.put(HomeScreenController());
    await tester.pumpWidget(GetMaterialApp(home: HomeScreen()));
    user.name.value = 'Asha';
    await tester.pump();
    expect(find.text('Hi Asha!'), findsOneWidget);
  });
}
