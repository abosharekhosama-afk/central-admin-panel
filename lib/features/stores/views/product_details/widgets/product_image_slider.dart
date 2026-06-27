import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/core/common/widgets/curved_edges/TCuvedEdgeWidget.dart';
import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/features/stores/controllers/images_controller.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TProductImageSlider extends StatelessWidget {
  const TProductImageSlider({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final bool dark = THelperFunctions.isDarkMode(context);
    final controller = Get.put(ImagesController());
    final images = controller.getAllProductImages(product);

    return Container(
      color: dark ? TColors.darkerGrey : TColors.lightContainer,
      child: Stack(
        children: [
          // الصورة الرئيسية
          SizedBox(
            height: 400,
            child: Padding(
              padding: const EdgeInsets.all(0),
              child: Center(
                child: Obx(() {
                  final image = controller.selectedProductImage.value;

                  return GestureDetector(
                    onTap: () => controller.showEnlargeImage(image),
                    child: TRoundedImage(
                      padding: 0.0,
                      width: double.infinity,
                      height: 400,
                      imageType: ImageType.network,
                      image: image,
                      fit: BoxFit.cover,
                    ),
                  );
                }),
              ),
            ),
          ),

          // شريط الصور المصغرة (Thumbnails)
          Positioned(
            bottom: 30,
            right: 0,
            left: TSizes.defaultSpace,
            child: SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const AlwaysScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (context, index) => Obx(() {
                  final imageSelected =
                      controller.selectedProductImage.value == images[index];
                  return TRoundedImage(
                    image: images[index],
                    imageType:
                        ImageType.network, // تأكدنا هنا أنها صورة من الإنترنت
                    width: 80,
                    backgroundColor: dark ? TColors.dark : TColors.white,
                    border: Border.all(
                      color: imageSelected
                          ? TColors.primary
                          : Colors.transparent,
                    ),
                    padding: 0,
                    fit: BoxFit.cover,
                  );
                }),
                separatorBuilder: (context, index) =>
                    const SizedBox(width: TSizes.spaceBtwItems),
                itemCount: images.length,
              ),
            ),
          ),

          // شريط العنوان العلوي (أيقونة المفضلة والرجوع)
          TAppBar(showBackArrow: true),
        ],
      ),
    );
  }
}














/*
class TProductImageSlider extends StatelessWidget {
  const TProductImageSlider({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final bool dark = THelperFunctions.isDarkMode(context);
    final controller = Get.put(ImagesController());
    final images = controller.getAllProductImages(product);

    return TCuvedEdgeWidget(
      child: Container(
        color: dark ? TColors.darkerGrey : TColors.lightContainer,
        child: Stack(
          children: [
            SizedBox(
              height: 400,
              child: Padding(
                padding: const EdgeInsets.all(TSizes.productImageRadius * 2),
                child: Center(
                  child: Obx(() {
                    final image = controller.selectedProductImage.value;
                    /*if (image.isNotEmpty) {
                      return GestureDetector(
                        onTap: () => controller.showEnlargeImage(image),
                        child: Image(image: AssetImage(image)),
                      );
                    }*/
                    /*return GestureDetector(
                      onTap: () => controller.showEnlargeImage(image),
                      child: Image(image: AssetImage(image)),
                    );*/
                     return CachedNetworkImage(
                      imageUrl: image,
                      progressIndicatorBuilder: (_, __, don) =>
                          CircularProgressIndicator(
                            value: don.progress,
                            color: TColors.primary,
                          ),
                    );
                  }),
                ),
              ),
            ),
            Positioned(
              bottom: 30,
              right: 0,
              left: TSizes.defaultSpace,
              child: SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: AlwaysScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) => Obx(() {
                    final imageSelected =
                        controller.selectedProductImage.value == images[index];
                    return TRoundedImage(
                      imageUrl: images[index],
                      isNetworkImage: true,
                      width: 80,
                      backgroundColor: dark ? TColors.dark : TColors.white,
                      border: Border.all(
                        color: imageSelected
                            ? TColors.primary
                            : Colors.transparent,
                      ),
                      onPressed: () =>
                          controller.selectedProductImage.value = images[index],
                      padding: EdgeInsets.zero,
                    );
                  }),
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: TSizes.spaceBtwItems),
                  itemCount: images.length,
                ),
              ),
            ),

            TAppbar(
              showBackArrow: true,
              actions: [FavouriteIcon(productId: product.id)],
            ),
          ],
        ),
      ),
    );
  }
}
*/