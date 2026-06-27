import 'package:admin_store_app/core/common/widgets/layouts/headers/headers.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DesktopLayout extends StatelessWidget {
  const DesktopLayout({super.key, this.body});
  final Widget? body;
  @override
  Widget build(BuildContext context) {
    final controller = SidebarController.instance;
    return Scaffold(
      key: controller.scaffoldKey,
      body: Row(
        children: [
          const Expanded(child: Sidebar()),
          Expanded(
            flex: 5,
            child: Column(
              children: [
                // الهيدر ثابت
                const Headers(),

                // هنا الجزء المتغير (Content Area)
                Expanded(child: Obx(() => controller.currentScreen.value)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
