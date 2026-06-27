import 'dart:io';
import 'package:admin_store_app/data/repositories/authentication_repository.dart';
import 'package:admin_store_app/features/admin/model/admin_model.dart';
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/popups/full_screen_loader.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AdminProfileController extends GetxController {
  static AdminProfileController get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  var admin = Rxn<AdminModel>();
  var isLoading = false.obs;
  var isEditing = false.obs; // وضع التعديل

  // Controllers لحقول النص
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  final profileFormKey = GlobalKey<FormState>();
  @override
  void onInit() {
    super.onInit();
    // افترضنا أن البيانات تأتي من مصدر ما، سأضع بيانات تجريبية هنا للتوضيح
    final adminId = AuthenticationRepository.instance.authUser?.uid;
    if (adminId != null) {
      fetchAdminData(adminId);
    }
    firstNameController = TextEditingController();
    lastNameController = TextEditingController();
  }

  Future<void> fetchAdminData(String adminId) async {
    try {
      isLoading.value = true;
      final admin = await AuthenticationRepository.instance.fetchAdminData(
        adminId,
      );
      this.admin.value = admin;
    } catch (e) {
      Get.snackbar("خطأ", "فشل جلب البيانات");
    } finally {
      isLoading.value = false;
    }
  }

  // تبديل وضع التعديل
  void toggleEditing() {
    if (isEditing.value) {
      // إذا كان يغلق وضع التعديل، نقوم بحفظ البيانات
      updateAdminName();
    } else {
      firstNameController.text = admin.value?.firstName ?? '';
      lastNameController.text = admin.value?.lastName ?? '';
      isEditing.value = true;
    }
  }

  Future<void> updateAdminName() async {
    try {
      isLoading.value = true;
      await _db.collection('Admins').doc(admin.value!.id).update({
        'firstName': firstNameController.text.trim(),
        'lastName': lastNameController.text.trim(),
      });

      // تحديث البيانات محلياً
      admin.value!.firstName = firstNameController.text.trim();
      admin.value!.lastName = lastNameController.text.trim();
      admin.refresh();

      isEditing.value = false;
      Get.snackbar("نجاح", "تم تحديث البيانات بنجاح");
    } catch (e) {
      Get.snackbar("خطأ", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // في ملف admin_profile_controller.dart

  Future<void> uploadProfilePicture() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 512, // تحديد العرض لتقليل حجم الملف وسرعة الرفع
      );

      if (image != null) {
        // استخدام Loader شفاف لعدم حجب الرؤية مع منع التفاعل
        TFullScreenLoader.openLoadingDialog(
          'جاري تحديث الصورة...',
          TImages.docerAnimation,
        );

        String filePath = 'Admins/${admin.value!.id}/profile_picture.jpg';
        Reference ref = _storage.ref().child(filePath);

        // الرفع
        await ref.putFile(File(image.path));
        String downloadUrl = await ref.getDownloadURL();

        // تحديث قاعدة البيانات
        await _db.collection('Admins').doc(admin.value!.id).update({
          'profilePicture': downloadUrl,
        });

        // تحديث المودل محلياً
        admin.value!.profilePicture = downloadUrl;
        admin.refresh();

        TFullScreenLoader.stopLoading();
        TLoaders.successSnackBar(
          title: 'تم بنجاح',
          message: 'تم تحديث الصورة الشخصية',
        );
      }
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(
        title: 'خطأ',
        message: 'حدث خطأ أثناء رفع الصورة: $e',
      );
    }
  }
}
