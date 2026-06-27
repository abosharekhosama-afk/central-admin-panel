import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class NotificationAdminController extends GetxController {
  static NotificationAdminController get instance => Get.find();

  // الحقول النصية
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  final storeIdController = TextEditingController();

  // متغيرات الحالة
  var isLoading = false.obs;
  var selectedTarget = 'all_app_users'.obs; // القيمة الافتراضية

  // قائمة الخيارات للمسؤول
  final Map<String, String> targetOptions = {
    'all_app_users': 'الجميع (زبائن ومتاجر)',
    'customers': 'الزبائن فقط',
    'store_owners': 'أصحاب المتاجر فقط',
    'specific_store': 'متجر معين (عبر الـ ID)',
  };

  Future<void> sendNotification() async {
    if (titleController.text.isEmpty || bodyController.text.isEmpty) {
      Get.snackbar(
        "تنبيه",
        "يرجى ملء العنوان ونص الرسالة",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orangeAccent,
      );
      return;
    }

    try {
      isLoading.value = true;

      // تحديد الـ Topic النهائي
      String finalTopic = selectedTarget.value;
      if (selectedTarget.value == 'specific_store') {
        if (storeIdController.text.isEmpty) throw "يرجى إدخال ID المتجر";
        finalTopic = "store_${storeIdController.text.trim()}";
      }

      // استدعاء الـ Cloud Function
      HttpsCallable callable = FirebaseFunctions.instance.httpsCallable(
        'sendSmartNotification',
      );

      final response = await callable.call(<String, dynamic>{
        'title': titleController.text.trim(),
        'body': bodyController.text.trim(),
        'topic': finalTopic,
        'storeId': selectedTarget.value == 'specific_store'
            ? storeIdController.text.trim()
            : "",
      });

      if (response.data['success']) {
        Get.snackbar(
          "نجاح",
          "تم إرسال الإشعار بنجاح",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        _clearFields();
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _clearFields() {
    titleController.clear();
    bodyController.clear();
    storeIdController.clear();
  }
}
