import 'dart:io';

import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/features/categories/controllers/category_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AddCategoryScreenMobile extends StatelessWidget {
  const AddCategoryScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CategoryController.instance;

    return Scaffold(
      appBar: TAppBar(title: const Text("إضافة تصنيف")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // اختيار الصورة (نفس منطق البانر الاحترافي)
            GestureDetector(
              onTap: () =>
                  controller.pickBannerImage(), // باستخدام دالة Pick الموحدة
              child: Obx(
                () => Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[200],
                    image: controller.selectedImage.value != null
                        ? DecorationImage(
                            image: FileImage(
                              File(controller.selectedImage.value!.path),
                            ),
                          )
                        : null,
                  ),
                  child: controller.selectedImage.value == null
                      ? const Icon(Iconsax.camera)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: controller.name,
              decoration: const InputDecoration(
                labelText: "اسم التصنيف",
                prefixIcon: Icon(Iconsax.category),
              ),
            ),
            const SizedBox(height: 16),

            // اختيار التصنيف الأب (Parent Category)
            Obx(
              () => DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "تصنيف أب (اختياري)",
                ),
                value: controller.parentId.value.isEmpty
                    ? null
                    : controller.parentId.value,
                items: controller.allCategories
                    .where((c) => c.parentId.isEmpty)
                    .map((c) {
                      return DropdownMenuItem(value: c.id, child: Text(c.name));
                    })
                    .toList(),
                onChanged: (val) => controller.parentId.value = val ?? "",
              ),
            ),

            const SizedBox(height: 16),
            Obx(
              () => CheckboxListTile(
                title: const Text("إظهار في القسم المميز (Featured)"),
                value: controller.isFeatured.value,
                onChanged: (val) => controller.isFeatured.value = val ?? false,
              ),
            ),

            const SizedBox(height: 32),
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isUploading.value
                      ? null
                      : () => controller.saveCategory(),
                  child: controller.isUploading.value
                      ? const CircularProgressIndicator()
                      : const Text("حفظ التصنيف"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
