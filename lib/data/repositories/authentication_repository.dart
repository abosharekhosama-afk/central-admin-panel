import 'package:admin_store_app/features/admin/model/admin_model.dart';
import 'package:admin_store_app/features/admin/screen/verify_email_screen.dart';
import 'package:admin_store_app/utils/exceptions/firebase_auth_exceptions.dart';
import 'package:admin_store_app/utils/exceptions/firebase_exceptions.dart';
import 'package:admin_store_app/utils/exceptions/format_exceptions.dart';
import 'package:admin_store_app/utils/exceptions/platform_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../routes/routes.dart';

class AuthenticationRepository extends GetxController {
  static AuthenticationRepository get instance => Get.find();

  // Variables
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get authUser => _auth.currentUser;

  bool get isAuthentication => _auth.currentUser != null;

  @override
  void onReady() {
    super.onReady();
    // ابدأ التوجيه فقط عندما يكون التطبيق جاهزاً تماماً
    screenRedirect();
  }

  // دالة فحص حالة التسجيل وإعادة التوجيه
  void screenRedirect() async {
    final user = _auth.currentUser;
    if (user != null) {
      if (user.emailVerified) {
        // إذا كان محققاً، نتحقق من وجوده في جدول الأدمن
        DocumentSnapshot adminDoc = await _db
            .collection('Admins')
            .doc(user.uid)
            .get();
        if (adminDoc.exists) {
          Get.offAllNamed(TRoutes.dashboard);
        } else {
          // إذا لم يكن أدمن، سجل خروجه
          await logout();
        }
      } else {
        // إذا لم يتم التحقق، أرسله لشاشة التحقق
        Get.offAll(() => VerifyEmailScreen(email: user.email));
      }
    } else {
      Get.offAllNamed(TRoutes.login);
    }
  }

  // إنشاء حساب جديد
  Future<UserCredential> registerWithEmail(
    String email,
    String password,
  ) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // تسجيل الدخول
  Future<UserCredential> loginWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<AdminModel> fetchAdminData(String adminId) async {
    final doc = await _db.collection('Admins').doc(adminId).get();
    if (doc.exists) {
      return AdminModel.fromSnapshot(doc);
    } else {
      throw "لم يتم العثور على بيانات المسؤول.";
    }
  }

  // حفظ بيانات الأدمن في Firestore
  Future<void> saveAdminRecord(AdminModel admin) async {
    await _db.collection("Admins").doc(admin.id).set(admin.toJson());
  }

  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw TFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw TFormatException();
    } on PlatformException catch (e) {
      throw TPlatformException(e.code).message;
    } catch (e) {
      throw "حدث خطا غير متوقع. الرجاء المحاولة مجددا";
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw TFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw TFormatException();
    } on PlatformException catch (e) {
      throw TPlatformException(e.code).message;
    } catch (e) {
      throw "حدث خطا غير متوقع. الرجاء المحاولة مجددا";
    }
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      //  await GoogleSignIn().signOut();
      Get.offAllNamed(TRoutes.login);
    } on FirebaseAuthException catch (e) {
      throw TFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw TFormatException();
    } on PlatformException catch (e) {
      throw TPlatformException(e.code).message;
    } catch (e) {
      throw "حدث خطا غير متوقع. الرجاء المحاولة مجددا";
    }
  }

  /*
  Future<UserCredential?> signInWithGoogle() async {
    try {
      //isLoading.value = true;

      // 1. بدء عملية تسجيل الدخول عبر جوجل
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      // 2. الحصول على تفاصيل المصادقة من الطلب
      final GoogleSignInAuthentication? googleAuth =
          await googleUser?.authentication;

      // 3. إنشاء كائن بيانات اعتماد جديد للفيربيز
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );

      // 4. تسجيل الدخول في فيربيز باستخدام بيانات جوجل
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw TFirebaseAuthException(e.code).message;
    } on PlatformException catch (e) {
      throw TPlatformException(e.code).message;
    } catch (e) {
      throw "حدث خطأ أثناء تسجيل الدخول عبر جوجل. حاول مجدداً";
    } finally {
      //isLoading.value = false;
    }
  }
*/
}
