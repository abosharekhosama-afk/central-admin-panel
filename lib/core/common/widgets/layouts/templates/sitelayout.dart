import 'package:admin_store_app/core/common/widgets/layouts/headers/headers.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:admin_store_app/core/common/widgets/responsive/responsive_design.dart';
import 'package:admin_store_app/core/common/widgets/responsive/screens/desktop_layout.dart';
import 'package:admin_store_app/core/common/widgets/responsive/screens/mobile_layout.dart';
import 'package:admin_store_app/core/common/widgets/responsive/screens/tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TSitelayout extends StatelessWidget {
  const TSitelayout({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SidebarController(), permanent: true);
    return Scaffold(
      key: controller.scaffoldKey,
      // نستخدم Obx هنا لضمان تحديث الشاشة بالكامل عند تغيير الـ Screen
      drawer: const Sidebar(), // السايد بار للـ Mobile
      appBar: Headers(scaffoldKey: controller.scaffoldKey),
      body: TResponsiveDesign(
        desktop: DesktopLayout(), // لا نمرر body هنا
        tablet: TabletLayout(),
        mobile: MobileLayout(),
      ),
    );
  }
}
