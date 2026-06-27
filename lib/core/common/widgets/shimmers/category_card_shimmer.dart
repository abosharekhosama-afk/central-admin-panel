import 'package:admin_store_app/core/common/widgets/shimmers/shimmer.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

class TCategoryCardShimmer extends StatelessWidget {
  const TCategoryCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return Padding(
      // نفس البادينج السفلي المستخدم في قائمة التصنيفات الحقيقية لضمان تباعد متطابق
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        // نفس البادينج الداخلي وهيكل الحواف والظلال الخاص بالبطاقة الأصلية
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: dark ? TColors.darkerGrey : Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // 1. محاكي الصورة (Leading) - متطابق مع أبعاد 60x60 وحواف دائرية 12
            const TShimmerEffect(width: 60, height: 60, radius: 12),
            const SizedBox(width: 15),

            // 2. محاكي النصوص (Title & Subtitle) داخل الـ ListTile
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // محاكي عنوان التصنيف الأساسي
                  const TShimmerEffect(
                    width: 140, // عرض منطقي ومناسب لعنوان التصنيف
                    height: 16,
                    radius: 4,
                  ),
                  const SizedBox(height: 8),

                  // محاكي السطر السفلي (التاغ والنص الفرعي)
                  Row(
                    children: [
                      // محاكي حاوية تاغ "مميز ✨"
                      const TShimmerEffect(width: 55, height: 16, radius: 5),
                      const SizedBox(width: 8),
                      // محاكي نص نوع التصنيف (رئيسي / فرعي)
                      const TShimmerEffect(width: 70, height: 12, radius: 4),
                    ],
                  ),
                ],
              ),
            ),

            // 3. محاكي السهم الخلفي (Trailing) المؤشر على إمكانية السحب
            const SizedBox(width: 10),
            const Padding(
              padding: EdgeInsets.only(
                left: 6.0,
              ), // محاذاة تناسب الأيقونة الأصلية
              child: TShimmerEffect(
                width: 18,
                height: 18,
                radius: 4, // انحناء خفيف لمحاكاة هيكل أيقونة Arrow_left
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/*
class TCategoryCardShimmer extends StatelessWidget {
  const TCategoryCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              // 1. محاكي الصورة (Leading)
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 15),

              // 2. محاكي النصوص
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // العنوان
                    Container(
                      width: double.infinity,
                      height: 15,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // الوصف أو النوع
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. محاكي السهم (Trailing)
              const SizedBox(width: 10),
              Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
*/