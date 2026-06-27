import 'package:admin_store_app/core/common/widgets/layouts/headers/headers.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:flutter/material.dart';

class TabletLayout extends StatelessWidget {
  const TabletLayout({super.key, this.body});
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    final controller = SidebarController.instance;
    return Scaffold(
      key: controller.scaffoldKey,
      drawer: const Sidebar(),
      appBar: Headers(scaffoldKey: controller.scaffoldKey),
      body: body ?? const SizedBox(),
    );
  }
}
