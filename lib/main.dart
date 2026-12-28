import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/firebase_options.dart';
import 'package:onelook/routes/account_routes.dart';
import 'package:onelook/routes/activity_routes.dart';
import 'package:onelook/routes/hydration_routes.dart';
import 'package:onelook/routes/manager_routes.dart';
import 'package:onelook/routes/progress_routes.dart';
import 'package:onelook/routes/settings_routes.dart';
import 'package:onelook/screens/auth/splash.dart';
import 'package:onelook/screens/auth/onboarding.dart';
import 'package:onelook/screens/auth/sign_up.dart';
import 'package:onelook/screens/auth/login.dart';
import 'package:onelook/screens/auth/forgot.dart';
import 'package:onelook/components/navbar/navbar.dart';
import 'package:onelook/screens/notifications/notifications.dart';
import 'binding/all_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  LicenseRegistry.addLicense(_fontLicense);
  runApp(const MyApp());
}

Stream<LicenseEntry> _fontLicense() async* {
  final text = await rootBundle.loadString('assets/fonts/OFL.txt');
  yield LicenseEntryWithLineBreaks(const ['Noto Sans'], text);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: ThemeData(fontFamily: TextStyles.fontFamily),
      // Every screen is light, so the icons of the system are dark.
      builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark
            .copyWith(statusBarColor: Colors.transparent),
        child: child!,
      ),
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      initialRoute: '/',
      getPages: [
        GetPage(
            name: '/', page: () => SplashScreen(), binding: SplashBinding()),
        GetPage(
            name: '/onboarding',
            page: () => OnboardingScreen(),
            binding: OnboardingBinding()),
        GetPage(
            name: '/signup',
            page: () => SignUpScreen(),
            binding: SignUpBinding()),
        GetPage(
            name: '/login', page: () => LoginScreen(), binding: LoginBinding()),
        GetPage(
            name: '/forgotpassword',
            page: () => ForgotScreen(),
            binding: ForgotBinding()),
        GetPage(name: '/confirm', page: () => ConfirmScreen()),
        GetPage(
            name: '/navbar', page: () => Navbar(), binding: NavbarBinding()),
        GetPage(name: '/notifications', page: () => NotificationsScreen()),
        ...accountRoutes,
        ...activityRoutes,
        ...managerRoutes,
        ...settingsRoutes,
        ...progressRoutes,
        ...hydrationRoutes,
      ],
    );
  }
}
