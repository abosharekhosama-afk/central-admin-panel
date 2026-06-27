import 'package:admin_store_app/features/dashboard/views/dashboard_screen.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SidebarController extends GetxController {
  static SidebarController get instance => Get.find();

  final activeItem = TRoutes.dashboard.obs;
  final hoverItem = "".obs;

  // للتبسيط الآن: اجعل الشاشة الابتدائية مجرد نص للتأكد من العمل
  final Rx<Widget> currentScreen = Rx<Widget>(DashboardScreen());

  // تأكد أنك لا تعرف هذا المفتاح في أي مكان آخر
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  void changeActiveItem(String route) => activeItem.value = route;

  void changeHoverItem(String route) {
    if (!isActive(route)) {
      hoverItem.value = route;
    }
  }

  void menuOnTap(String route, Widget screen) {
    if (activeItem.value != route) {
      activeItem.value = route;

      // تأكد أن الشاشة (screen) التي ترسلها هي محتوى الشاشة فقط
      // (مثلاً DashboardContent) وليست TSitelayout مرة أخرى.
      currentScreen.value = screen;

      // إغلاق الدرور في الجوال فقط
      if (scaffoldKey.currentState?.isDrawerOpen ?? false) {
        scaffoldKey.currentState?.closeDrawer();
      }
    }
  }

  /*
  void menuOnTap(String route, Widget screen) {
    if (activeItem.value != route) {
      activeItem.value = route;
      currentScreen.value = screen;

      if (Get.key.currentContext != null &&
          TDeviceUtils.isMobileScreen(Get.key.currentContext!)) {
        if (scaffoldKey.currentState?.isDrawerOpen ?? false) {
          scaffoldKey.currentState?.closeDrawer();
        }
      }
    }
  }
*/
  /*
  void menuOnTap(String route, Widget screen) {
    if (!isActive(route)) {
      changeActiveItem(route);

      // تحديث المحتوى الداخلي (هذا لن يغلق السايد بار أو يعيد بناء الهيدر)
      currentScreen.value = screen;

      // إغلاق الدرور فقط إذا كنا على الموبايل
      if (TDeviceUtils.isMobileScreen(Get.context!)) {
        if (scaffoldKey.currentState?.isDrawerOpen ?? false) {
          Get.back();
        }
      }
    }
  }
*/
  bool isActive(String route) => activeItem.value == route;
  bool isHovering(String route) => hoverItem.value == route;
}
