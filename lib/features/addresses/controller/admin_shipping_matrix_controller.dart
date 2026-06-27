import 'package:admin_store_app/data/repositories/Shipping_Matrix_Repository.dart';
import 'package:admin_store_app/features/addresses/model/Shipping_Rate_Matrix_Model.dart';
import 'package:admin_store_app/features/addresses/model/shipping_rate_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminShippingMatrixController extends GetxController {
  static AdminShippingMatrixController get instance => Get.find();

  final repository = Get.put(ShippingMatrixRepository());
  final scrollController = ScrollController();
  final searchController = TextEditingController();

  // متغيرات القوائم المنسدلة للنافذة المنبثقة
  RxList<ShippingRateModel> availableAddresses = <ShippingRateModel>[].obs;
  ShippingRateModel? selectedFromAddress;
  ShippingRateModel? selectedToAddress;
  final feeController = TextEditingController();

  // متغيرات مصفوفة عرض الشحن المرفقة بالصفحة والـ Pagination
  RxList<ShippingRateMatrixModel> matrixRates = <ShippingRateMatrixModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isMoreLoading = false.obs;
  RxBool hasMoreData = true.obs;
  DocumentSnapshot? lastDocument;

  String currentSearchQuery = '';

  @override
  void onInit() {
    super.onInit();
    fetchMatrixRates();
    loadDropdownData();
    scrollController.addListener(_scrollListener);
  }

  // تحميل بيانات القوائم المنسدلة من كوليكشن العناوين الحالي
  Future<void> loadDropdownData() async {
    try {
      final data = await repository.fetchExistingAddresses();
      availableAddresses.assignAll(data);
    } catch (e) {
      Get.snackbar("خطأ", e.toString());
    }
  }

  // جلب أول 10 مستندات للمصفوفة
  Future<void> fetchMatrixRates() async {
    try {
      isLoading.value = true;
      hasMoreData.value = true;
      lastDocument = null;

      final snapshot = await repository.getShippingRates(
        limit: 10,
        searchQuery: currentSearchQuery,
      );

      if (snapshot.docs.isNotEmpty) {
        lastDocument = snapshot.docs.last;
        matrixRates.assignAll(
          snapshot.docs
              .map((doc) => ShippingRateMatrixModel.fromSnapshot(doc))
              .toList(),
        );
      } else {
        matrixRates.clear();
        hasMoreData.value = false;
      }
    } catch (e) {
      Get.snackbar("خطأ في الجلب", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // الاستماع للتمرير لجلب 10 مستندات أخرى (Pagination)
  void _scrollListener() async {
    if (scrollController.position.pixels ==
            scrollController.position.maxScrollExtent &&
        !isMoreLoading.value &&
        hasMoreData.value &&
        currentSearchQuery.isEmpty) {
      try {
        isMoreLoading.value = true;
        final snapshot = await repository.getShippingRates(
          lastDoc: lastDocument,
          limit: 10,
        );

        if (snapshot.docs.isNotEmpty) {
          lastDocument = snapshot.docs.last;
          matrixRates.addAll(
            snapshot.docs
                .map((doc) => ShippingRateMatrixModel.fromSnapshot(doc))
                .toList(),
          );
        } else {
          hasMoreData.value = false;
        }
      } catch (e) {
        print(e.toString());
      } finally {
        isMoreLoading.value = false;
      }
    }
  }

  // البحث البرمجي
  void searchRates(String query) {
    currentSearchQuery = query.trim();
    fetchMatrixRates();
  }

  // حفظ عملية الإدخال أو التعديل
  Future<void> submitShippingRate({String? existingId}) async {
    if (feeController.text.isEmpty) {
      Get.snackbar("تنبيه", "الرجاء إدخال تكلفة التوصيل");
      return;
    }

    try {
      String docId;
      String fromGov, fromCity, toGov, toCity;
      String fromStreet, toStreet;

      if (existingId == null) {
        if (selectedFromAddress == null || selectedToAddress == null) {
          Get.snackbar("تنبيه", "الرجاء اختيار نقطة البداية والنهاية");
          return;
        }
        fromGov = selectedFromAddress!.governorate ?? '';
        fromCity = selectedFromAddress!.city ?? '';
        fromStreet = selectedFromAddress!.street ?? '';
        toGov = selectedToAddress!.governorate ?? '';
        toCity = selectedToAddress!.city ?? '';
        toStreet = selectedToAddress!.street ?? '';

        docId = ShippingRateMatrixModel.generateMatrixId(
          fromID: selectedFromAddress!.id,
          toID: selectedToAddress!.id,
        );
      } else {
        // في حالة التعديل نقرأ البيانات الأصلية المفككة من الـ ID
        final split = existingId.split('__');
        final firstPart = split[0].split('_');
        final secondPart = split[1].split('_');
        fromGov = firstPart[0];
        fromCity = firstPart[1];
        fromStreet = firstPart[2];
        toGov = secondPart[0];
        toCity = secondPart[1];
        toStreet = secondPart[2];
        docId = existingId;
      }

      final newRate = ShippingRateMatrixModel(
        id: docId,
        fromGovernorate: fromGov,
        fromCity: fromCity,
        fromStreet: fromStreet,
        toGovernorate: toGov,
        toCity: toCity,
        toStreet: toStreet,
        deliveryFee: double.parse(feeController.text),
      );

      await repository.saveShippingRate(newRate);
      fetchMatrixRates(); // إعادة تحديث القائمة
      Get.back(); // إغلاق الديلوج
      clearInputs();
      Get.snackbar("نجاح العملية", "تم حفظ تسعيرة الشحن بنجاح");
    } catch (e) {
      Get.snackbar("خطأ", e.toString());
    }
  }

  // حذف تسعيرة
  Future<void> removeRate(String id) async {
    try {
      await repository.deleteShippingRate(id);
      matrixRates.removeWhere((element) => element.id == id);
      Get.snackbar("نجاح", "تم حذف التسعيرة بنجاح");
    } catch (e) {
      Get.snackbar("خطأ", e.toString());
    }
  }

  void clearInputs() {
    selectedFromAddress = null;
    selectedToAddress = null;
    feeController.clear();
  }
}
