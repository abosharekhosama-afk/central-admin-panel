import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';

class TAddressShimmer extends StatelessWidget {
  const TAddressShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      itemCount: 5, // عرض 5 عناصر وهمية أثناء التحميل
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Container(
          decoration: BoxDecoration(
            color: dark ? TColors.darkerGrey : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Shimmer.fromColors(
            baseColor: dark ? Colors.grey[850]! : Colors.grey[300]!,
            highlightColor: dark ? Colors.grey[700]! : Colors.grey[100]!,
            child: Column(
              children: [
                // رأس البطاقة (المحافظة)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 20,
                  ),
                  title: Container(width: 100, height: 15, color: Colors.white),
                  trailing: const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.white,
                  ),
                ),

                // عناصر داخلية وهمية (المدن والشوارع)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // اسم المدينة
                      Container(width: 80, height: 12, color: Colors.white),
                      const SizedBox(height: 12),

                      // بطاقة الشارع الوهمية
                      Container(
                        height: 60,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
