import 'package:admin_store_app/data/repositories/authentication_repository.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RouteMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    // إذا لم يكن المستخدم مسجلاً، وجهه لشاشة اختيار نوع الحساب
    // 1. التحقق من تسجيل الدخول

    final auth = Get.find<AuthenticationRepository>();

    if (!auth.isAuthentication) {
      return const RouteSettings(name: TRoutes.login);
    }

    // 2. التحقق من الصلاحية (Admin Only)
    // نفترض أن لديك حقل isAdmin في الـ Repository الخاص بك
    /*if (!AuthenticationRepository.instance.isAdmin) {
      return const RouteSettings(name: TRoutes.login); 
    }*/

    return null;
  }
}
