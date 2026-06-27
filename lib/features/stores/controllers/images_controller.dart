import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/device/device_utility.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ImagesController extends GetxController {
  static ImagesController get instance => Get.find();

  RxString selectedProductImage = "".obs;

  List<String> getAllProductImages(ProductModel product) {
    // final storage = TfirebaseStorageService.instance;
    Set<String> images = {};
    images.add(product.thumbnail);

    selectedProductImage.value = product.thumbnail;

    if (product.images != null) {
      images.addAll(product.images!);
    }

    if (product.productVariation != null ||
        product.productVariation!.isNotEmpty) {
      images.addAll(product.productVariation!.map((e) => e.image));
    }

    return images.toList();
  }

  void showEnlargeImage(String image) {
    Get.to(
      fullscreenDialog: true,
      () => Dialog.fullscreen(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: TSizes.defaultSpace),
              child: TRoundedImage(
                width: double.infinity,
                height: TDeviceUtils.getScreenHeight() * 0.8,
                imageType: ImageType.network,
                image: image,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwSections),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 150,
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  child: Text("Close"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
