import 'package:admin_store_app/core/common/widgets/texts%20copy/TProductsTitleText.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class TTextProductDetail extends StatelessWidget {
  const TTextProductDetail({
    super.key,
    required this.title,
    required this.subTitle,
  });
  final String title, subTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TproductText(title: title, smallSize: true),
        const SizedBox(width: TSizes.spaceBtwItems),
        Text(subTitle),
      ],
    );
  }
}
