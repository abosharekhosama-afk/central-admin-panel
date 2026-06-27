import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MobileLayout extends StatelessWidget {
  const MobileLayout({super.key, this.body});
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    final controller = SidebarController.instance;
    return Obx(() => controller.currentScreen.value);
  }
}
