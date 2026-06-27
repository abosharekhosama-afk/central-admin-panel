import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class Tsocialbuttons extends StatelessWidget {
  const Tsocialbuttons({super.key});

  @override
  Widget build(BuildContext context) {
    //final controller = Get.put(StoreSignupController());
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: TColors.grey),
          ),
          child: IconButton(
            onPressed: () {},
            icon: Image(
              height: TSizes.iconMd,
              width: TSizes.iconMd,
              image: AssetImage(TImages.facebook),
            ),
          ),
        ),
        const SizedBox(width: TSizes.spaceBtwItems),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: TColors.grey),
          ),
          child: IconButton(
            onPressed: () {},
            icon: Image(
              height: TSizes.iconMd,
              width: TSizes.iconMd,
              image: AssetImage(TImages.google),
            ),
          ),
        ),
      ],
    );
  }
}
