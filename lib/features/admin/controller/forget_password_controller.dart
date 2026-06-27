import 'package:admin_store_app/data/repositories/authentication_repository.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPasswordController extends GetxController {
  static ForgetPasswordController get instance => Get.find();

  final email = TextEditingController();
  final isLoading = false.obs;
  GlobalKey<FormState> forgetPasswordFormKey = GlobalKey<FormState>();

  /// دالة إرسال البريد
  sendPasswordResetEmail() async {
    try {
      isLoading.value = true;

      // التحقق من الحقل
      if (!forgetPasswordFormKey.currentState!.validate()) {
        isLoading.value = false;
        return;
      }

      // إرسال الرابط عبر المستودع
      await AuthenticationRepository.instance.sendPasswordResetEmail(
        email.text.trim(),
      );

      isLoading.value = false;

      // رسالة نجاح
      TLoaders.successSnackBar(
        title: 'تم إرسال الرابط',
        message: 'يرجى مراجعة بريدك الإلكتروني لإعادة تعيين كلمة المرور.',
      );

      // التوجه لشاشة النجاح أو شاشة تأكيد الإرسال
      Get.toNamed(TRoutes.resetPassword, arguments: email.text.trim());
    } catch (e) {
      isLoading.value = false;
      TLoaders.errorSnackBar(title: 'فشل العملية', message: e.toString());
    }
  }
}
