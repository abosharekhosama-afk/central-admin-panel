import 'package:admin_store_app/core/common/widgets/shimmers/order_card_shimmer.dart';
import 'package:admin_store_app/features/orders/controllers/store_order_controller.dart';
import 'package:admin_store_app/features/orders/models/store_orders_model.dart';
import 'package:admin_store_app/features/orders/views/orders/Orders/order_detail_screen.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderListTab extends StatelessWidget {
  final String statusTab;
  final String storeId;
  const OrderListTab({
    super.key,
    required this.statusTab,
    required this.storeId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = StoreOrderController.instance;

    return Obx(() {
      // 1. إذا كان التطبيق يقوم بالبحث في الفايربيز حالياً، اعرض مؤشر التحميل الخاص بالبحث
      if (controller.isSearchingFirebase.value) {
        return const Center(
          child: CircularProgressIndicator(color: TColors.primary),
        );
      }

      // اختيار القائمة الصحيحة بناءً على التبويب

      List<StoreOrdersModel> orders = _getFilteredOrders(controller, statusTab);
      if (controller.isLoading.value) {
        return ListView.builder(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          itemCount: 8, // عدد البطاقات الوهمية
          itemBuilder: (_, __) => const TOrderCardShimmer(),
        );
      }
      // 3. التحقق من خلو البيانات
      if (orders.isEmpty) {
        return Center(
          child: Text(
            controller.isUserSearchingNow.value
                ? "لا توجد نتائج مطابقة في هذا القسم"
                : "لا توجد طلبات في هذا القسم",
            style: const TextStyle(fontSize: 15, color: Colors.grey),
          ),
        );
      }

      // استبدل الـ ListView.builder في ملف order_list_tab.dart
      return RefreshIndicator(
        onRefresh: () => controller.fetchInitialOrders(storeId),
        child: ListView.builder(
          controller: controller.scrollController, // ربط الكنترولر هنا
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          physics:
              const AlwaysScrollableScrollPhysics(), // لضمان عمل الـ RefreshIndicator حتى لو كانت القائمة قصيرة
          itemCount: orders.length + (controller.isMoreLoading.value ? 1 : 0),
          itemBuilder: (_, index) {
            if (index < orders.length) {
              final order = orders[index];
              return TOrderCard(order); // ويدجت الكارد الخاص بك
            } else {
              return const Padding(
                padding: EdgeInsets.all(10),
                child: Center(child: CircularProgressIndicator()),
              );
            }
          },
        ),
      );
    });
  }

  List<StoreOrdersModel> _getFilteredOrders(
    StoreOrderController controller,
    String status,
  ) {
    // تحديد المصدر الرئيسي للبيانات: إما نتائج البحث أو القائمة الكلية للطلبات
    List<StoreOrdersModel> sourceList = controller.isUserSearchingNow.value
        ? controller.filteredOrders
        : controller.allStoreOrders;
    // تصفية القائمة المختارة بناءً على التبويب الحالي المقروء من الـ StatusTab
    switch (status) {
      case 'new':
        return sourceList
            .where((o) => o.status == OrderStatus.pending)
            .toList();
      case 'processing':
        return sourceList
            .where((o) => o.status == OrderStatus.accepted)
            .toList();
      case 'ready':
        return sourceList
            .where(
              (o) =>
                  o.status == OrderStatus.readyForPickup ||
                  o.status == OrderStatus.shipped,
            )
            .toList();
      case 'cancelled':
        return sourceList
            .where((o) => o.status == OrderStatus.rejected)
            .toList();
      case 'picked_up':
        return sourceList
            .where((o) => o.status == OrderStatus.shipped)
            .toList();
      default:
        return sourceList
            .where((o) => o.status == OrderStatus.rejected)
            .toList();
    }
  }

  Widget TOrderCard(StoreOrdersModel order) {
    return GestureDetector(
      onTap: () => Get.to(() => OrderDetailScreen(order: order)),
      child: Container(
        margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
        padding: const EdgeInsets.all(TSizes.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha((0.1 * 255).round()),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // أيقونة ملونة حسب الحالة
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: TColors.primary.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.inventory_2_rounded,
                color: TColors.primary,
              ),
            ),
            const SizedBox(width: TSizes.spaceBtwItems),

            // بيانات الطلب
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "طلب #${order.storeOrderId}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${order.orderDate.toString().split(' ')[0]} • ${order.items.length} عناصر",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            ),

            // السعر أو أيقونة الانتقال
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
