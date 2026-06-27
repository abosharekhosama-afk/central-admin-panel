import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/core/common/widgets/shimmers/product_card_shimmer.dart';
import 'package:admin_store_app/features/stores/controllers/product_controller.dart';
import 'package:admin_store_app/features/stores/views/product_grid_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreProductsScreen extends StatelessWidget {
  const StoreProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storeId = Get.arguments['StoreId'];
    final controller = Get.put(ProductController(storeId: storeId));

    return Scaffold(
      appBar: TAppBar(
        title: Text("إدارة المنتجات"),
        actions: [
          IconButton(
            icon: Icon(Icons.visibility_off_outlined),
            onPressed: () => _showHideAllDialog(controller),
            tooltip: "إخفاء الكل",
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return GridView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // عنصرين في كل صف
              mainAxisExtent:
                  290, // الارتفاع الكلي (190 صورة + 100 تفاصيل تقريباً)
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemCount: 6, // عرض 6 عناصر مؤقتة
            itemBuilder: (_, __) => const TProductCardShimmer(),
          );
        }

        return GridView.builder(
          padding: EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            mainAxisExtent: 280,
          ),
          itemCount: controller.products.length,
          itemBuilder: (context, index) {
            final product = controller.products[index];
            return TDelayedFadeIn(
              delayInMilliseconds:
                  300 + (index * 100), // نفس منطق التأخير الخاص بك
              // تأخير تصاعدي لكل عنصر
              child: ProductGridCard(product: product),
            );
          },
        );
      }),
    );
  }

  void _showHideAllDialog(ProductController controller) {
    Get.defaultDialog(
      title: "إخفاء كل المنتجات",
      middleText:
          "هل أنت متأكد من رغبتك في إخفاء جميع منتجات هذا المتجر عن المشترين؟",
      textConfirm: "تأكيد",
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.hideAllProducts();
        Get.back();
      },
    );
  }
}
