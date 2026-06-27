import 'package:admin_store_app/features/orders/controllers/store_order_controller.dart';
import 'package:admin_store_app/features/orders/views/orders/Orders/order_list_tap.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderTap extends StatelessWidget {
  const OrderTap({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(StoreOrderController);
    final storeId = Get.arguments['StoreId'];

    return DefaultTabController(
      length: 4, // الأربعة أقسام التي طلبتها
      child: Scaffold(
        backgroundColor: TColors.primaryBackground,
        appBar: AppBar(
          title: const Text("إدارة طلبات المتجر"),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: TColors.primary,
            tabs: [
              Tab(text: "جديدة"),
              Tab(text: "قيد التجهيز"),
              Tab(text: "جاهزة للاستلام"),
              Tab(text: "مرفوضة"),
              Tab(text: "تم تسليمها"), // تبويب جديد للطلبات المستلمة
            ],
          ),
        ),
        body: TabBarView(
          children: [
            OrderListTab(statusTab: 'new', storeId: storeId),
            OrderListTab(statusTab: 'processing', storeId: storeId),
            OrderListTab(statusTab: 'ready', storeId: storeId),
            OrderListTab(statusTab: 'cancelled', storeId: storeId),
            OrderListTab(statusTab: 'picked_up', storeId: storeId),
          ],
        ),
      ),
    );
  }
}
