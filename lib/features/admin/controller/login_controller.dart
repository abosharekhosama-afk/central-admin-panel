import 'package:admin_store_app/data/repositories/authentication_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  //final _db = FirebaseFirestore.instance;
  final email = TextEditingController();
  final password = TextEditingController();
  final isLoading = false.obs;
  GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  Future<void> login() async {
    try {
      isLoading.value = true;
      if (!loginFormKey.currentState!.validate()) return;

      await AuthenticationRepository.instance.loginWithEmail(
        email.text,
        password.text,
      );
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /*
  Future<void> googleSignIn() async {
    try {
      final userCredential = await AuthenticationRepository.instance
          .signInWithGoogle();

      if (userCredential != null) {
        // التحقق هل هذا المستخدم مسجل لدينا كأدمن في Firestore؟
        final adminExists = await _db
            .collection('Admins')
            .doc(userCredential.user!.uid)
            .get();

        if (!adminExists.exists) {
          // إذا كان مستخدماً جديداً، نقوم بإنشاء سجل له كأدمن (أو نرفض دخوله حسب سياستك)
          final newAdmin = AdminModel(
            id: userCredential.user!.uid,
            firstName: userCredential.user!.displayName?.split(' ').first ?? '',
            lastName: userCredential.user!.displayName?.split(' ').last ?? '',
            email: userCredential.user!.email ?? '',
            phoneNumber: userCredential.user!.phoneNumber ?? '',
            profilePicture: userCredential.user!.photoURL ?? '',
          );
          await AuthenticationRepository.instance.saveAdminRecord(newAdmin);
        }

        AuthenticationRepository.instance.screenRedirect();
      }
    } catch (e) {
      Get.snackbar("خطأ", e.toString());
    }
  }
*/
}
