import 'dart:io';
import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import '../controllers/banner_controller.dart';

class CreateBannerScreenMobile extends StatelessWidget {
  const CreateBannerScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BannerController());

    return Scaffold(
      appBar: TAppBar(title: const Text("إضافة بانر جديد")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. منطقة اختيار ومعاينة الصورة
              const Text(
                "صورة البانر",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => controller.pickBannerImage(),
                child: Obx(
                  () => Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey[300]!),
                      image: controller.selectedImage.value != null
                          ? DecorationImage(
                              image: FileImage(
                                File(controller.selectedImage.value!.path),
                              ),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: controller.selectedImage.value == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Iconsax.image, size: 40, color: Colors.grey),
                              SizedBox(height: 8),
                              Text(
                                "اضغط لاختيار صورة (1200x600)",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // 2. إعدادات البانر
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'الشاشة المستهدفة (Target Screen)',
                  prefixIcon: Icon(Iconsax.screenmirroring),
                ),
                items: ['Home', 'Shop', 'Settings', 'Search'].map((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (val) => controller.targetScreen.value = val ?? '',
              ),

              const SizedBox(height: 16),

              Obx(
                () => SwitchListTile(
                  title: const Text("حالة البانر (نشط)"),
                  subtitle: const Text("سيظهر البانر في التطبيق فور تفعيله"),
                  value: controller.isActive.value,
                  onChanged: (val) => controller.isActive.value = val,
                  secondary: const Icon(Iconsax.status),
                ),
              ),

              const SizedBox(height: 48),

              // 3. زر الحفظ
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isUploading.value
                        ? null
                        : () => controller.addBanner(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                    child: controller.isUploading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("رفع وإضافة البانر"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
