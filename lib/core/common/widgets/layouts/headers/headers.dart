import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/core/common/widgets/shimmers/shimmer.dart';
import 'package:admin_store_app/features/admin/controller/profile_controller.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/constants/text_strings.dart';
import 'package:admin_store_app/utils/device/device_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class Headers extends StatelessWidget implements PreferredSizeWidget {
  const Headers({super.key, this.scaffoldKey});
  final GlobalKey<ScaffoldState>? scaffoldKey;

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
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // للأندرويد
        statusBarBrightness: Brightness.light, // للـ iOS
      ),
      child: Container(
        decoration: BoxDecoration(
          color: TColors.white,
          border: Border(bottom: BorderSide(color: TColors.grey, width: 1)),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: TSizes.md,
          vertical: TSizes.sm,
        ),
        child: SafeArea(
          top: true,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TSizes.md,
              vertical: TSizes.sm,
            ),
            child: AppBar(
              leading: !TDeviceUtils.isDesktopScreen(context)
                  ? IconButton(
                      onPressed: () => scaffoldKey?.currentState?.openDrawer(),
                      icon: const Icon(Iconsax.menu),
                    )
                  : null,
              title: TDeviceUtils.isDesktopScreen(context)
                  ? SizedBox(
                      width: 400,
                      child: TextFormField(
                        decoration: InputDecoration(
                          prefixIcon: Icon(Iconsax.search_normal),
                          hintText: "البحث...",
                        ),
                      ),
                    )
                  : null,
              actions: [
                if (!TDeviceUtils.isDesktopScreen(context))
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Iconsax.search_normal),
                  ),

                IconButton(
                  onPressed: () {},
                  icon: const Icon(Iconsax.notification),
                ),
                const SizedBox(width: TSizes.spaceBtwItems / 2),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Obx(() {
                      final controller = AdminProfileController.instance;
                      final profileImage =
                          controller.admin.value?.profilePicture;

                      // إذا كانت البيانات قيد التحميل، اعرض الشيمر
                      if (controller.isLoading.value) {
                        return const TShimmerEffect(
                          width: 40,
                          height: 40,
                          radius: 40,
                        );
                      }
                      return InkWell(
                        onTap: () => Get.toNamed(TRoutes.profile),
                        child: TRoundedImage(
                          // إذا كان الرابط موجود نستخدم network، وإلا نستخدم الصورة الافتراضية (user)
                          imageType: profileImage != null
                              ? ImageType.network
                              : ImageType.asset,
                          image: profileImage ?? TImages.user,

                          padding: 0,
                          width: 40,
                          height: 40,
                          applyImageRadius: true,
                          borderRadius: 40, // لجعلها دائرية تماماً
                          // إضافة Shimmer أثناء تحميل صورة الشبكة نفسها (اختياري حسب تصميم TRoundedImage)
                        ),
                      );
                    }),
                    const SizedBox(width: TSizes.sm),

                    if (!TDeviceUtils.isMobileScreen(context))
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "اسامة احمد ابو شرخ",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            TTexts.adminEmail,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize =>
      Size.fromHeight(TDeviceUtils.getAppBarHeight() + 15);
}






/*
class Headers extends StatelessWidget implements PreferredSizeWidget {
  const Headers({super.key, this.scaffoldKey});
  final GlobalKey<ScaffoldState>? scaffoldKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: TColors.white,
        border: Border(bottom: BorderSide(color: TColors.grey, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: TSizes.md,
        vertical: TSizes.sm,
      ),
      child: AppBar(
        leading: !TDeviceUtils.isDesktopScreen(context)
            ? IconButton(
                onPressed: () => scaffoldKey?.currentState?.openDrawer(),
                icon: const Icon(Iconsax.menu),
              )
            : null,
        title: TDeviceUtils.isDesktopScreen(context)
            ? SizedBox(
                width: 400,
                child: TextFormField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Iconsax.search_normal),
                    hintText: "البحث...",
                  ),
                ),
              )
            : null,
        actions: [
          if (!TDeviceUtils.isDesktopScreen(context))
            IconButton(
              onPressed: () {},
              icon: const Icon(Iconsax.search_normal),
            ),

          IconButton(onPressed: () {}, icon: const Icon(Iconsax.notification)),
          const SizedBox(width: TSizes.spaceBtwItems / 2),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(() {
                StoreController.instance;
                // final profileImage = controller.store.value.profilePicture;

                // إذا كانت البيانات قيد التحميل، اعرض الشيمر
                /*  if (controller.profileLoading.value) {
                  return const TShimmerEffect(
                    width: 40,
                    height: 40,
                    radius: 40,
                  );
                }*/

                return InkWell(
                  //onTap: () => Get.toNamed(TRoutes.storeProfileScreen),
                  child: TRoundedImage(
                    // إذا كان الرابط موجود نستخدم network، وإلا نستخدم الصورة الافتراضية (user)
                    /* imageType: profileImage.isNotEmpty
                        ? ImageType.network
                        : ImageType.asset,*/
                    image: TImages.user,
                    //profileImage.isNotEmpty
                    // ? profileImage
                    // : TImages.user,
                    padding: 0,
                    width: 40,
                    height: 40,
                    applyImageRadius: true,
                    borderRadius: 40,
                    imageType: ImageType.asset, // لجعلها دائرية تماماً
                    // إضافة Shimmer أثناء تحميل صورة الشبكة نفسها (اختياري حسب تصميم TRoundedImage)
                  ),
                );
              }),
              const SizedBox(width: TSizes.sm),

              if (!TDeviceUtils.isMobileScreen(context))
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "اسامة احمد ابو شرخ",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      TTexts.adminEmail,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(TDeviceUtils.getAppBarHeight() + 15);
}
*/