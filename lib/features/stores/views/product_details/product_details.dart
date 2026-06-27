import 'package:admin_store_app/core/common/widgets/texts%20copy/section_heading.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/features/stores/views/product_details/widgets/productMetaData.dart';
import 'package:admin_store_app/features/stores/views/product_details/widgets/product_attributs.dart';
import 'package:admin_store_app/features/stores/views/product_details/widgets/product_image_slider.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:flutter/services.dart';
import 'package:readmore/readmore.dart'; // تأكد من إضافة المكتبة في pubspec.yaml
import 'package:iconsax/iconsax.dart';

class ProductDetails extends StatelessWidget {
  const ProductDetails({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // جعل الخلفية شفافة
        statusBarIconBrightness: Brightness.dark, // للأندرويد: أيقونات سوداء
        statusBarBrightness: Brightness.light, // للـ iOS: أيقونات سوداء
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark, // للأندرويد
        statusBarBrightness: Brightness.light, // للـ iOS
      ),
      child: Scaffold(
        // زر عائم لتعديل المنتج (لمسة احترافية لتطبيقات الأدمن)
        body: SingleChildScrollView(
          child: Column(
            children: [
              /// 1. سلايدر الصور (يأخذ الجزء العلوي)
              TProductImageSlider(product: product),

              /// 2. تفاصيل المنتج
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: TSizes.defaultSpace,
                  vertical: TSizes.defaultSpace,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// السعر، الاسم، الحالة، الماركة
                    TProductmetadata(product: product),
                    const SizedBox(height: TSizes.spaceBtwItems),

                    /// الخصائص (الألوان، المقاسات) - تظهر فقط إذا كان منتجاً متغيراً
                    if (product.isVariableProduct) ...[
                      const Divider(),
                      const SizedBox(height: TSizes.spaceBtwItems / 2),
                      TProductAttributs(product: product),
                      const SizedBox(height: TSizes.spaceBtwItems),
                    ],

                    const Divider(),
                    const SizedBox(height: TSizes.spaceBtwItems),

                    /// عنوان قسم الوصف
                    const sectionHeading(
                      labelText: "الوصف",
                      showButtton: false,
                    ),
                    const SizedBox(height: TSizes.spaceBtwItems),

                    /// نص الوصف مع ميزة "عرض المزيد"
                    ReadMoreText(
                      product.description ?? "لا يوجد وصف متوفر لهذا المنتج.",
                      trimLines: 4,
                      textAlign: TextAlign.justify,
                      trimMode: TrimMode.Line,
                      trimCollapsedText: " عرض المزيد",
                      trimExpandedText: " عرض أقل",
                      moreStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                      lessStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: TColors.textSecondary,
                        height: 1.5, // زيادة التباعد بين الأسطر لراحة العين
                      ),
                    ),

                    const SizedBox(height: TSizes.spaceBtwSections),

                    /// قسم إضافي (مثال: معلومات الشحن أو السياسات)
                    const Divider(),
                    const SizedBox(height: TSizes.spaceBtwItems),
                    const sectionHeading(
                      labelText: "معلومات إضافية",
                      showButtton: false,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Iconsax.info_circle,
                        color: TColors.primary,
                      ),
                      title: const Text("سياسة الاسترجاع والضمان"),
                      trailing: const Icon(Iconsax.arrow_right_3, size: 18),
                      onTap: () {},
                    ),

                    const SizedBox(
                      height: TSizes.spaceBtwSections * 2,
                    ), // مساحة في النهاية
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




/*
class ProductDetails extends StatelessWidget {
  const ProductDetails({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    //final bool dark = THelperFunctions.isDarkMode(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            TProductImageSlider(product: product),

            Padding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TProductmetadata(product: product),
                  if (product.isVariableProduct)
                    TProductAttributs(product: product),

                  //if (product.isSingleProduct)
                  const SizedBox(height: TSizes.spaceBtwSections),
                  sectionHeading(
                    labelText: "الوصف",
                    showButtton: false,
                    padding: EdgeInsets.all(0),
                  ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  /*ReadMoreText(
                    product.description ?? "",
                    trimLines: 2,
                    trimMode: TrimMode.Line,
                    trimCollapsedText: "عرض المزيد",
                    trimExpandedText: "أقل",
                    moreStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                    lessStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),*/
                  const Divider(),

                  const SizedBox(height: TSizes.spaceBtwSections),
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