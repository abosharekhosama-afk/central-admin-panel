import 'package:admin_store_app/data/repositories/user_repository.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AllUsersController extends GetxController {
  static AllUsersController get instance => Get.find();

  final userRepository = Get.put(UserRepository());
  final scrollController = ScrollController();

  RxList<UserModel> allUsers = <UserModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isMoreLoading = false.obs;
  DocumentSnapshot? lastDocument;
  final searchController = TextEditingController();

  @override
  void onInit() {
    fetchInitialUsers();
    setupScrollListener();
    super.onInit();
  }

  // الاستماع للتمرير للأسفل
  void setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        fetchMoreUsers();
      }
    });
  }

  Future<void> fetchInitialUsers() async {
    try {
      isLoading.value = true;
      // نطلب البيانات ونمرر null للمستند الأخير في البداية
      final result = await userRepository.fetchUsers(limit: 15);

      allUsers.assignAll(result.users);
      lastDocument = result.lastDoc; // حفظ المستند الأخير لاستخدامه لاحقاً
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMoreUsers() async {
    if (isMoreLoading.value || lastDocument == null) return;

    try {
      isMoreLoading.value = true;

      // نمرر lastDocument المخزن مسبقاً للـ Repository
      final result = await userRepository.fetchUsers(
        limit: 10,
        lastDoc: lastDocument,
      );

      if (result.users.isNotEmpty) {
        allUsers.addAll(result.users);
        lastDocument = result.lastDoc; // تحديث المستند الأخير بالجديد
      } else {
        lastDocument = null; // لا توجد بيانات أخرى
      }
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isMoreLoading.value = false;
    }
  }

  // دالة مساعدة للحصول على آخر مستند من Firebase
  Future<DocumentSnapshot?> _getLastDocument() async {
    final query = await FirebaseFirestore.instance
        .collection(UserModel.getUserCollectionName)
        .where(FieldPath.documentId, isEqualTo: allUsers.last.id)
        .get();
    return query.docs.isNotEmpty ? query.docs.first : null;
  }

  void searchUsers() async {
    // الحصول على النص وتجريده من المساحات الزائدة
    String query = searchController.text.trim();

    if (query.isEmpty) {
      fetchInitialUsers(); // إذا فرغ الحقل، نعود للقائمة الأساسية
      return;
    }

    try {
      isLoading.value = true;

      // تنفيذ البحث في المستودع
      final results = await userRepository.searchUsers(query);

      allUsers.assignAll(results);
      lastDocument =
          null; // نلغي التحميل التدريجي أثناء البحث لتجنب خلط النتائج

      if (results.isEmpty) {
        TLoaders.warningSnackBar(
          title: 'لا توجد نتائج',
          message: 'لم يتم العثور على مستخدم بهذا الاسم.',
        );
      }
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ في البحث', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void search(String query) async {
    if (query.isEmpty) {
      fetchInitialUsers();
      return;
    }
    // تنفيذ البحث
    try {
      isLoading.value = true;
      final results = await userRepository.searchUsers(query);
      allUsers.assignAll(results);
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ في البحث', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
