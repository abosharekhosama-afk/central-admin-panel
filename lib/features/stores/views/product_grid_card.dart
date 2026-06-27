import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/core/common/widgets/texts%20copy/text_price.dart';
import 'package:admin_store_app/features/stores/controllers/product_controller.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/features/stores/views/product_details/product_details.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart'; // مكتبة أيقونات عصرية

class ProductGridCard extends StatelessWidget {
  const ProductGridCard({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final controller = ProductController.instance;
    bool isHidden = product.productVisibility == ProductVisibility.hidden;

    return GestureDetector(
      onTap: () => Get.to(() => ProductDetails(product: product)),
      child: Container(
        // إزالة الهوامش الخارجية لتأخذ الصورة عرض البطاقة بالكامل
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20), // انحناء أكثر نعومة
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 8), // ظل سفلي يعطي عمقاً
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 1. صورة المنتج (أطول، عرض كامل، انحناء علوي)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  child: TRoundedImage(
                    image: product.thumbnail,
                    imageType: ImageType.network,
                    height: 190, // زيادة الارتفاع لتبدو الصورة أرقى
                    width: double.infinity,
                    padding: 0,
                    fit: BoxFit.cover,
                    applyImageRadius: false, // نعتمد على ClipRRect الخارجي
                  ),
                ),

                /// زر الحالة (تصميم عائم وأنيق)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      constraints: const BoxConstraints(), // تقليل حجم الزر
                      padding: const EdgeInsets.all(6),
                      icon: Icon(
                        isHidden ? Iconsax.eye_slash : Iconsax.eye,
                        size: 18,
                        color: isHidden ? Colors.red : TColors.primary,
                      ),
                      onPressed: () =>
                          controller.toggleProductVisibility(product),
                    ),
                  ),
                ),
              ],
            ),

            /// 2. تفاصيل المنتج
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // العنوان بخط أوضح
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: TColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // السعر بشكل عصري
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TTextPrice(
                            price: product.price.toString(),
                            isLarge: false, // الحجم الصغير يبدو أرقى في الجريد
                          ),
                          if (product.salePrice > 0)
                            TTextPrice(
                              price: product.salePrice.toString(),
                              lineThrough: true,
                            ),
                        ],
                      ),

                      // أيقونة صغيرة للمخزون
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: TColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "مخزن: ${product.stock}",
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: TColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}





/*
class ProductGridCard extends StatelessWidget {
  const ProductGridCard({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final controller = ProductController.instance;
    bool isHidden = product.productVisibility == ProductVisibility.hidden;

    return GestureDetector(
      onTap: () =>
          Get.to(() => ProductDetails(product: product)), // التوجه للتفاصيل
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المنتج مع زر الحالة
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                  child: TRoundedImage(
                    image: product.thumbnail,
                    imageType: ImageType.network,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    // backgroundColor: Colors.white.withOpacity(0.9),
                    icon: Icon(
                      isHidden ? Icons.visibility_off : Icons.visibility,
                      color: isHidden ? Colors.red : Colors.blue,
                    ),
                    onPressed: () =>
                        controller.toggleProductVisibility(product),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      TTextPrice(
                        price: product.price.toString(),
                        isLarge: true,
                      ),
                      if (product.salePrice > 0) ...[
                        SizedBox(width: 8),
                        TTextPrice(
                          price: product.salePrice.toString(),
                          lineThrough: true,
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    "المخزون: ${product.stock}",
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/