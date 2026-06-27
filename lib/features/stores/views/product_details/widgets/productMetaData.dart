import 'package:admin_store_app/core/common/widgets/containers/rounded_container.dart';
import 'package:admin_store_app/core/common/widgets/images/t_circular_image.dart';
import 'package:admin_store_app/core/common/widgets/texts%20copy/TProductsTitleText.dart';
import 'package:admin_store_app/core/common/widgets/texts%20copy/text_price.dart';
import 'package:admin_store_app/features/stores/controllers/product_controller.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

class TProductmetadata extends StatelessWidget {
  const TProductmetadata({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final bool dark = THelperFunctions.isDarkMode(context);
    final controller = ProductController.instance;
    final salePercentage = controller.calculateSalePercentage(
      product.price,
      product.salePrice,
    );
    final stockStatus = controller.getProductStockStatus(product.stock);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 1. اسم المنتج (العنوان الرئيسي)
        TproductText(
          title: product.title,
          // يفضل إضافة ستايل هنا لجعل الخط أكبر (مثلاً fontSize: 20, fontWeight: FontWeight.bold)
        ),
        const SizedBox(height: TSizes.spaceBtwItems / 1.5),

        /// 2. السعر ونسبة الخصم
        Row(
          children: [
            // السعر الحالي (الرئيسي)
            TTextPrice(
              price: controller.getProductPrice(product),
              isLarge: true, // تفعيله ليكون السعر بارزاً
            ),
            const SizedBox(width: TSizes.spaceBtwItems),

            // السعر القديم (إذا وجد خصم)
            if (salePercentage != null) ...[
              Text(
                "\$${product.price}",
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: TColors.darkGrey,
                ),
              ),
              const SizedBox(width: TSizes.spaceBtwItems / 2),

              // تاغ الخصم
              TRoundedContainer(
                radius: TSizes.sm,
                backgroundColor: TColors.secondary.withOpacity(
                  0.8,
                ), // لون مميز للخصم
                padding: const EdgeInsets.symmetric(
                  horizontal: TSizes.sm,
                  vertical: TSizes.xs,
                ),
                child: Text(
                  "$salePercentage% خصم",
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge!.apply(color: TColors.black),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: TSizes.spaceBtwItems),

        /// 3. الحالة والماركة في سطر واحد لتوفير المساحة
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // حالة المخزون بلمسة ملونة
            Row(
              children: [
                const TproductText(title: "الحالة: ", smallSize: true),
                Text(
                  stockStatus,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: product.stock > 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // الماركة (شعار واسم)
            if (product.brande != null)
              Row(
                children: [
                  TCircularImage(
                    image: product.brande!.image,
                    width: 24,
                    height: 24,
                    overlayColor: dark ? TColors.white : TColors.black,
                  ),
                  const SizedBox(width: TSizes.xs),
                  Text(
                    product.brande!.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}




/*
class TProductmetadata extends StatelessWidget {
  const TProductmetadata({super.key, required this.product});
  final ProductModel product;
  @override
  Widget build(BuildContext context) {
    final bool dark = THelperFunctions.isDarkMode(context);
    final controller = ProductController.instance;
    final salePercentage = controller.calculateSalePercentage(
      product.price,
      product.salePrice,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (salePercentage != null)
              TRoundedContainer(
                radius: TSizes.sm,
                backgroundColor: TColors.primary.withOpacity(0.8),
                padding: EdgeInsets.symmetric(
                  horizontal: TSizes.sm,
                  vertical: TSizes.xs,
                ),
                child: Text(
                  "$salePercentage%",
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge!.apply(color: TColors.black),
                ),
              ),
            if (salePercentage != null)
              const SizedBox(width: TSizes.spaceBtwItems),
            if (product.isSingleProduct && product.salePrice > 0)
              Text(
                "\$${product.price}",
                style: Theme.of(context).textTheme.titleSmall!.apply(
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            const SizedBox(width: TSizes.spaceBtwItems / 1.5),
            TTextPrice(
              price: controller.getProductPrice(product),
              isLarge: false,
            ),
          ],
        ),
        const SizedBox(width: TSizes.spaceBtwItems),
        TproductText(title: product.title),
        const SizedBox(width: TSizes.spaceBtwItems / 1.5),
        TTextProductDetail(
          title: "الحالة",
          subTitle: controller.getProductStockStatus(product.stock),
        ),
        const SizedBox(width: TSizes.spaceBtwItems / 1.5),
        Row(
          children: [
            TCircularImage(
              image: product.brande != null ? product.brande!.image : "",
              //isNetworkImage: true,
              width: 32,
              height: 32,
              overlayColor: dark ? TColors.white : TColors.black,
            ),
          ],
        ),
      ],
    );
  }
}
*/