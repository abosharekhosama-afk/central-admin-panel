import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/core/common/widgets/shimmers/banner_shimmer.dart';
import 'package:admin_store_app/data/services/finance_service.dart';
import 'package:admin_store_app/features/banners/controllers/banner_controller.dart';
import 'package:admin_store_app/features/banners/models/banner_model.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/utils/constants/colors.dart';

class BannersScreenMobile extends StatelessWidget {
  const BannersScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BannerController());
    final ser = Get.put(FinanceService());

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: TAppBar(
        title: const Text(
          "إدارة البانرات",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => controller.fetchBanners(),
            icon: const Icon(Iconsax.refresh_2, color: TColors.primary),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(TRoutes.addBanner),
        label: const Text("إضافة بانر جديد"),
        icon: const Icon(Iconsax.add_square),
        backgroundColor: TColors.primary,
        elevation: 10,
        //shadowColor: TColors.primary.withOpacity(0.5),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                children: [
                  // شيمر للقسم الأول (مثلاً عنصرين)
                  const TBannerShimmer(),
                  const SizedBox(height: 20),
                  const TBannerShimmer(),

                  const SizedBox(height: 40),

                  // شيمر للقسم الثاني
                  const TBannerShimmer(),
                ],
              ),
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // القسم الأول: المميزة
                  _buildSectionHeader(
                    "البانرات المميزة",
                    controller.featuredBanners.length,
                    Iconsax.star5,
                  ),
                  const SizedBox(height: 16),
                  _buildBannerGrid(controller.featuredBanners, controller),

                  const SizedBox(height: 32),

                  // القسم الثاني: العادية
                  _buildSectionHeader(
                    "البانرات العادية",
                    controller.regularBanners.length,
                    Iconsax.element_3,
                  ),
                  const SizedBox(height: 16),
                  _buildBannerGrid(controller.regularBanners, controller),
                ]),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSectionHeader(String title, int count, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: TColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: TColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "$count بانر",
            style: const TextStyle(
              color: TColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerGrid(
    List<BannerModel> banners,
    BannerController controller,
  ) {
    if (banners.isEmpty) return _buildEmptyState();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: banners.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1, // عرض بانر واحد في الصف ليعطي فخامة ومساحة للتحكم
        mainAxisExtent: 240,
        mainAxisSpacing: 20,
      ),
      itemBuilder: (_, index) {
        final banner = banners[index];
        return TDelayedFadeIn(
          delayInMilliseconds: 300 + (index * 100), // نفس منطق التأخير الخاص بك
          // تأخير تصاعدي لكل عنصر
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // 1. صورة البانر
                  TRoundedImage(
                    image: banner.imageUrl,
                    imageType: ImageType.network,
                    applyImageRadius: true,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),

                  // 2. تدرج لوني لتوضيح النصوص
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.1),
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. زر الحذف (أعلى اليمين)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => _confirmDelete(banner, controller),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Iconsax.trash,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),

                  // 4. معلومات البانر والتحكم (أسفل)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "شاشة الوجهة: ${banner.targetScreen}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                banner.acttive
                                    ? "مرئي للعملاء الآن"
                                    : "مخفي من التطبيق",
                                style: TextStyle(
                                  color: banner.acttive
                                      ? Colors.greenAccent
                                      : Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),

                          // سويتش التعديل (إظهار/إخفاء)
                          Transform.scale(
                            scale: 0.9,
                            child: Switch(
                              value: banner.acttive,
                              activeColor: Colors.greenAccent,
                              onChanged: (value) => controller
                                  .toggleBannerStatus(banner.id, value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(Iconsax.image, size: 50, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          const Text(
            "لا توجد بانرات متاحة حالياً",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BannerModel banner, BannerController controller) {
    Get.defaultDialog(
      title: "حذف البانر",
      middleText: "هل أنت متأكد من حذف هذا البانر نهائياً؟",
      textConfirm: "حذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        controller.deleteBanner(banner);
        Get.back();
      },
    );
  }
}



/*
class BannersScreenMobile extends StatelessWidget {
  const BannersScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BannerController());

    return Scaffold(
      appBar: TAppBar(
        title: const Text("إدارة البانرات الإعلانية"),
        actions: [
          IconButton(
            onPressed: () => controller.fetchBanners(),
            icon: const Icon(Iconsax.refresh),
          ),
        ],
      ),

      // زر إضافة بانر جديد بتصميم عصري
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Get.toNamed(TRoutes.addBanner), // تأكد من تسجيل المسار في Routes
        label: const Text("إضافة بانر"),
        icon: const Icon(Iconsax.add),
        backgroundColor: const Color(0xFF4B68FF),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // القسم الأول: البانرات المميزة (Featured)
                _buildSectionHeader(
                  "البانرات المميزة (Featured)",
                  controller.featuredBanners.length,
                ),
                const SizedBox(height: 16),
                _buildBannerGrid(controller.featuredBanners, isFeatured: true),

                const SizedBox(height: 40),

                // القسم الثاني: البانرات العادية
                _buildSectionHeader(
                  "البانرات العادية",
                  controller.regularBanners.length,
                ),
                const SizedBox(height: 16),
                _buildBannerGrid(controller.regularBanners, isFeatured: false),
              ],
            ),
          ),
        );
      }),
    );
  }

  // هندسة رأس القسم
  Widget _buildSectionHeader(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // بناء شبكة عرض البانرات
  Widget _buildBannerGrid(
    List<BannerModel> banners, {
    required bool isFeatured,
  }) {
    if (banners.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(child: Text("لا توجد بانرات في هذا القسم")),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: banners.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // بانرين في كل صف (يناسب الويب والتابلت)
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        mainAxisExtent: 220, // ارتفاع الكارد
      ),
      itemBuilder: (_, index) {
        final banner = banners[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              // عرض الصورة باستخدام الـ Widget الذي تملكه
              Expanded(
                child: TRoundedImage(
                  image: banner.imageUrl,
                  imageType: ImageType.network,
                  applyImageRadius: true,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          banner.targetScreen,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          banner.acttive ? "نشط" : "متوقف",
                          style: TextStyle(
                            color: banner.acttive ? Colors.green : Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Iconsax.edit, size: 20),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Iconsax.trash,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
*/