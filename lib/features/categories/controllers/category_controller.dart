import 'package:admin_store_app/data/repositories/category_repository.dart';
import 'package:admin_store_app/data/services/image_service.dart';
import 'package:admin_store_app/features/categories/models/category_model.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CategoryController extends GetxController {
  static CategoryController get instance => Get.find();

  final isLoading = false.obs;
  final isUploading = false.obs;
  final RxList<CategoryModel> allCategories = <CategoryModel>[].obs;
  final Rx<XFile?> selectedImage = Rx<XFile?>(null);

  // حقول الإدخال
  final name = TextEditingController();
  final isFeatured = false.obs;
  final parentId = "".obs;

  @override
  void onInit() {
    fetchCategories();
    super.onInit();
  }

  // جلب البيانات
  Future<void> fetchCategories() async {
    try {
      isLoading.value = true;
      final categories = await CategoryRepository.instance.getAllCategories();
      allCategories.assignAll(categories);
    } finally {
      isLoading.value = false;
    }
  }

  // حفظ التصنيف
  Future<void> saveCategory() async {
    try {
      isUploading.value = true;
      if (selectedImage.value == null) throw "يرجى اختيار صورة";

      // رفع الصورة باستخدام الخدمة العالمية
      final imageUrl = await TImageService.uploadImage(
        'Categories/',
        selectedImage.value!,
      );

      final newCategory = CategoryModel(
        id: '',
        name: name.text.trim(),
        image: imageUrl,
        isFeatured: isFeatured.value,
        parentId: parentId.value,
      );

      await CategoryRepository.instance.addCategory(newCategory);
      TLoaders.successSnackBar(
        title: 'تم بنجاح',
        message: 'تم إنشاء التصنيف الجديد',
      );
      fetchCategories();
      Get.back();
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isUploading.value = false;
    }
  }

  /// هذه هي الدالة المطلوبة
  Future<void> pickBannerImage() async {
    // استدعاء خدمة الصور لفتح المعرض واختيار صورة
    final image = await TImageService.pickImage();

    // إذا اختار المستخدم صورة بالفعل، يتم تخزينها في المتغير المراقب
    if (image != null) {
      selectedImage.value = image;
    }
  }

  // داخل CategoryController
  Future<void> updateCategory() async {
    try {
      isUploading.value = true;
      if (selectedImage.value == null) throw "يرجى اختيار صورة";

      // رفع الصورة باستخدام الخدمة العالمية
      final imageUrl = await TImageService.uploadImage(
        'Categories/',
        selectedImage.value!,
      );

      final newCategory = CategoryModel(
        id: '',
        name: name.text.trim(),
        image: imageUrl,
        isFeatured: isFeatured.value,
        parentId: parentId.value,
      );

      await CategoryRepository.instance.updateCategory(newCategory);
      TLoaders.successSnackBar(
        title: 'تم التحديث',
        message: 'تم حفظ البيانات الجديدة',
      );
      fetchCategories(); // إعادة جلب القائمة
      Get.back(); // إغلاق الـ BottomSheet
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      isLoading.value = true;

      // 1. الحذف من قاعدة البيانات
      await CategoryRepository.instance.deleteCategory(categoryId);

      // 2. التحديث المحلي للقائمة لإزالتها من الشاشة فوراً
      allCategories.removeWhere((cat) => cat.id == categoryId);

      TLoaders.successSnackBar(
        title: "تم بنجاح",
        message: "تم حذف التصنيف بنجاح",
      );
    } catch (e) {
      TLoaders.errorSnackBar(title: "خطأ", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
