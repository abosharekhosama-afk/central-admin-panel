import 'package:admin_store_app/features/AdminRequests/server/CancellationRemoteDataSourceImpl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum ReviewFilter { all, cancellations, returns }

class CancellationController extends GetxController {
  final CancellationRemoteDataSource _dataSource;

  CancellationController(this._dataSource);

  // طلبات المراجعة وقائمة الفلترة
  var allRequests = <Map<String, dynamic>>[].obs;
  var filteredRequests = <Map<String, dynamic>>[].obs;

  var isListLoading = false.obs;
  var isActionLoading = false.obs;
  var currentFilter = ReviewFilter.all.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReviewRequests();
  }

  // 1. جلب البيانات من الفايرستور
  Future<void> fetchReviewRequests() async {
    isListLoading.value = true;
    try {
      final requests = await _dataSource.getAdminReviewRequests();
      allRequests.assignAll(requests);
      applyFilter(currentFilter.value); // تطبيق الفلتر الحالي فور الجلب
    } catch (e) {
      _showSnackBar(
        title: 'خطأ في الجلب',
        message: e.toString(),
        isError: true,
      );
    } finally {
      isListLoading.value = false;
    }
  }

  // 2. نظام الفلترة الذكي (Client-Side Filtering لأداء صاروخي)
  void applyFilter(ReviewFilter filter) {
    currentFilter.value = filter;
    if (filter == ReviewFilter.all) {
      filteredRequests.assignAll(allRequests);
    } else if (filter == ReviewFilter.cancellations) {
      filteredRequests.assignAll(
        allRequests
            .where((req) => req['requestType'] == 'cancel_prepared_item')
            .toList(),
      );
    } else if (filter == ReviewFilter.returns) {
      filteredRequests.assignAll(
        allRequests
            .where((req) => req['requestType'] == 'return_shipped_item')
            .toList(),
      );
    }
  }

  // 3. إرسال قرار الأدمن (قبول أو رفض)
  Future<bool> submitAdminAction({
    required String storeOrderId,
    required String productId,
    required String action,
    required String adminNotes,
  }) async {
    isActionLoading.value = true;
    try {
      final result = await _dataSource.processItemCancellation(
        storeOrderId: storeOrderId,
        productId: productId,
        action: action,
        adminNotes: adminNotes,
      );

      if (result['success'] == true) {
        _showSnackBar(
          title: 'عملية ناجحة',
          message: 'تم تحديث حالة المنتج بنجاح وتصفية الحسابات.',
          isError: false,
        );
        //await fetchReviewRequests(); // تحديث القائمة التلقائي لإخفاء الطلب المعالج
        return true;
      } else {
        _showSnackBar(
          title: 'فشلت العملية',
          message: result['message'] ?? 'حدث خطأ ما',
          isError: true,
        );
        return false;
      }
    } catch (e) {
      _showSnackBar(
        title: 'خطأ في التنفيذ',
        message: e.toString(),
        isError: true,
      );
      return false;
    } finally {
      isActionLoading.value = false;
    }
  }

  void _showSnackBar({
    required String title,
    required String message,
    required bool isError,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: isError
          ? const Color(0xFFFFE5E5)
          : const Color(0xFFE5FFE5),
      colorText: isError ? const Color(0xFFD32F2F) : const Color(0xFF388E3C),
      borderRadius: 16,
      margin: const EdgeInsets.all(16),
    );
  }
}
