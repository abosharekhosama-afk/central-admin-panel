import 'package:admin_store_app/features/admin/model/admin_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_store_app/data/repositories/authentication_repository.dart';

class SignupController extends GetxController {
  static SignupController get instance => Get.find();

  // المراقبون (Observers) لإدارة الحالة
  final hidePassword = true.obs; // لإظهار وإخفاء كلمة المرور
  final isLoading = false.obs; // لحالة التحميل في الزر

  // المتحكمات في حقول النصوص
  final email = TextEditingController();
  final lastName = TextEditingController();
  final firstName = TextEditingController();
  final password = TextEditingController();
  final phoneNumber = TextEditingController();

  GlobalKey<FormState> signupFormKey =
      GlobalKey<FormState>(); // مفتاح الفورم للتحقق

  /// دالة إنشاء الحساب
  Future<void> signup() async {
    try {
      // 1. بدء التحميل
      isLoading.value = true;

      // 2. التحقق من صحة المدخلات (Validator)
      if (!signupFormKey.currentState!.validate()) {
        isLoading.value = false;
        return;
      }

      // 3. إنشاء الحساب في Firebase Auth
      final userCredential = await AuthenticationRepository.instance
          .registerWithEmail(email.text.trim(), password.text.trim());

      // 4. تجهيز مودل الأدمن لحفظه في Firestore
      final newAdmin = AdminModel(
        id: userCredential.user!.uid,
        firstName: firstName.text.trim(),
        lastName: lastName.text.trim(),
        email: email.text.trim(),
        phoneNumber: phoneNumber.text.trim(),
      );

      // 5. حفظ البيانات في Firestore
      await AuthenticationRepository.instance.saveAdminRecord(newAdmin);

      // 6. نجاح العملية
      isLoading.value = false;
      Get.snackbar("نجاح", "تم إنشاء حساب الأدمن بنجاح");

      // الانتقال للوحة التحكم
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      isLoading.value = false;
      // معالجة الأخطاء (مثل إيميل مستخدم مسبقاً أو كلمة مرور ضعيفة)
      Get.snackbar(
        "خطأ في الإنشاء",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red,
      );
    }
  }
}
