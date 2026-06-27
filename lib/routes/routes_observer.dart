import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class RoutesObserver extends GetObserver {
  @override
  void didPop(Route<dynamic>? route, Route<dynamic>? previousRoute) {
    final sidbarController = Get.put(SidebarController());

    if (previousRoute != null) {
      for (var routName in TRoutes.sidebarMenuItems) {
        if (previousRoute.settings.name == routName) {
          sidbarController.activeItem.value = routName;
        }
      }
    }
  }
}
