import 'package:flutter/material.dart';
import 'package:onelook/screens/activity/activity.dart';
import 'package:onelook/screens/home/home.dart';
import 'package:onelook/screens/progress/progress.dart';
import 'package:onelook/screens/account/logout_button.dart';
import 'package:onelook/screens/settings/setting.dart';

class NavbarData {
  // List of screens
  // Built on demand: HomeScreen looks up its controller, which is replaced
  // whenever the navbar route is opened again.
  static List<Widget> get screens => [
    HomeScreen(),
    const ActivityScreen(),
    const ProgressScreen(),
    const SettingScreen(footer: LogoutButton()),
  ];

  static const labels = ['Home', 'Activities', 'Progress', 'Settings'];

  // List of icons
  static final List<String> icons = [
    'assets/navbar/home.png',
    'assets/navbar/activity.png',
    'assets/navbar/progress.png',
    'assets/navbar/settings.png',
  ];

  // List of filled icons
  static final List<String> filledIcons = [
    'assets/navbar/homefill.png',
    'assets/navbar/activityfill.png',
    'assets/navbar/progressfill.png',
    'assets/navbar/settingsfill.png',
  ];
}
