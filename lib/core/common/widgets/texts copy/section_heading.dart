import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

class sectionHeading extends StatelessWidget {
  const sectionHeading({
    super.key,
    required this.labelText,
    required this.showButtton,
    this.labelButton = "View All",
    this.onPressed,
    this.textColor,
    this.padding = const EdgeInsets.symmetric(horizontal: TSizes.defaultSpace),
  });

  final String labelText;
  final bool showButtton;
  final Color? textColor;
  final String labelButton;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool dark = THelperFunctions.isDarkMode(context);
    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            labelText,
            style: Theme.of(context).textTheme.headlineSmall!.apply(
              color: dark ? TColors.white : TColors.dark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (showButtton)
            TextButton(
              onPressed: onPressed,
              child: Text(
                labelButton,
                style: Theme.of(context).textTheme.bodyMedium!.apply(
                  color: dark ? TColors.grey : TColors.darkerGrey,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
