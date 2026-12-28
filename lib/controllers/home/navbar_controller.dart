import 'package:get/get.dart';

class NavbarController extends GetxController {
  static const homeTab = 0;
  static const activityTab = 1;
  static const progressTab = 2;

  var selectedIndex = homeTab.obs;

  void changeIndex(int index) {
    selectedIndex.value = index;
  }
}
