import 'package:admin_store_app/core/common/widgets/chips/rounded_choice_chips.dart';
import 'package:admin_store_app/core/common/widgets/containers/rounded_container.dart';
import 'package:admin_store_app/core/common/widgets/texts%20copy/TProductsTitleText.dart';
import 'package:admin_store_app/core/common/widgets/texts%20copy/section_heading.dart';
import 'package:admin_store_app/core/common/widgets/texts%20copy/text_price_detail.dart';
import 'package:admin_store_app/core/common/widgets/texts%20copy/textproductdetail.dart';
import 'package:admin_store_app/features/stores/controllers/variation_controller.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TProductAttributs extends StatelessWidget {
  const TProductAttributs({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final bool dark = THelperFunctions.isDarkMode(context);
    final controller = Get.put(VariationController());
    return Obx(
      () => Column(
        children: [
          if (controller.selectedVariation.value.id.isNotEmpty)
            TRoundedContainer(
              padding: EdgeInsets.all(TSizes.md),
              backgroundColor: dark ? TColors.darkerGrey : TColors.grey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      sectionHeading(
                        labelText: "الخيار",
                        showButtton: false,
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(width: TSizes.spaceBtwItems),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TTextPriceDetail(
                            labele: "السعر",
                            oldPrice:
                                "${controller.selectedVariation.value.price}",
                            newPrice: controller.getVariationPrice(),
                          ),
                          TTextProductDetail(
                            title: "المخزون",
                            subTitle: controller.variationStockStats.value,
                          ),
                        ],
                      ),
                    ],
                  ),
                  TproductText(
                    title: controller.selectedVariation.value.description ?? "",
                    smallSize: true,
                    maxLine: 4,
                  ),
                ],
              ),
            ),
          const SizedBox(height: TSizes.spaceBtwItems),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: product.productAttribute!
                .map(
                  (attribute) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionHeading(
                        labelText: attribute.name ?? "",
                        showButtton: false,
                        padding: EdgeInsets.all(0),
                      ),
                      SizedBox(height: TSizes.spaceBtwItems / 2),
                      Obx(
                        () => Wrap(
                          spacing: 8,
                          children: attribute.values!.map((value) {
                            final isSelected =
                                controller.selectedAttributes[attribute.name] ==
                                value;
                            final available = controller
                                .getAttributesAvailableInVariation(
                                  product.productVariation!,
                                  attribute.name!,
                                )
                                .contains(value);
                            return TChoiceChip(
                              text: value,
                              selected: isSelected,
                              onSelected: available
                                  ? (selected) {
                                      if (selected && available) {
                                        controller.onAttributeSelected(
                                          product,
                                          attribute.name ?? "",
                                          value,
                                        );
                                      }
                                    }
                                  : null,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
