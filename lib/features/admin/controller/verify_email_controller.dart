import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:admin_store_app/data/repositories/authentication_repository.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';

class VerifyEmailController extends GetxController {
  static VerifyEmailController get instance => Get.find();

  @override
  void onInit() {
    sendEmailVerification(); // إرسال الرابط فور الدخول
    setTimerForAutoRedirect(); // بدء الفحص التلقائي
    super.onInit();
  }

  /// إرسال رابط التحقق
  Future<void> sendEmailVerification() async {
    try {
      await AuthenticationRepository.instance.sendEmailVerification();
      TLoaders.successSnackBar(
        title: 'تم إرسال البريد',
        message: 'يرجى التحقق من صندوق الوارد الخاص بك وتفعيل حسابك.',
      );
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ!', message: e.toString());
    }
  }

  /// مؤقت للفحص التلقائي لحالة التحقق
  void setTimerForAutoRedirect() {
    Timer.periodic(const Duration(seconds: 3), (timer) async {
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;
      if (user?.emailVerified ?? false) {
        timer.cancel(); // إيقاف المؤقت
        AuthenticationRepository.instance.screenRedirect(); // التوجيه التلقائي
      }
    });
  }

  /// فحص يدوي عند ضغط زر "استمرار"
  Future<void> checkEmailVerificationStatus() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null && currentUser.emailVerified) {
      AuthenticationRepository.instance.screenRedirect();
    } else {
      TLoaders.warningSnackBar(
        title: 'لم يتم التحقق',
        message: 'يرجى تفعيل الحساب من خلال الرابط المرسل لبريدك أولاً.',
      );
    }
  }
}
