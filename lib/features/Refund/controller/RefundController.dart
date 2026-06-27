import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iconsax/iconsax.dart';

class RefundController extends GetxController {
  static RefundController get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // المتغيرات
  RxString selectedTab = 'pending'.obs; // التبويب المختار
  RxString searchQuery = ''.obs; // نص البحث

  // جلب الطلبات بناءً على الحالة والبحث
  Stream<List<Map<String, dynamic>>> getRefundRequests() {
    return _db
        .collection('RejectedRefunds')
        .where('status', isEqualTo: selectedTab.value)
        //.orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print(
            "Fetched Docs: ${snapshot.docs.length}",
          ); // للتأكد من وصول المستندات
          var list = snapshot.docs.map((doc) => doc.data()).toList();

          if (searchQuery.value.isNotEmpty) {
            return list.where((item) {
              final orderId = item['orderId']?.toString().toLowerCase() ?? '';
              final userName = item['userName']?.toString().toLowerCase() ?? '';
              final search = searchQuery.value.toLowerCase();
              return orderId.contains(search) || userName.contains(search);
            }).toList();
          }
          return list;
        });
  }

  /*Stream<List<Map<String, dynamic>>> getRefundRequests() {
    return _db
        .collection('RejectedRefunds')
        .where('status', isEqualTo: selectedTab.value)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          var list = snapshot.docs.map((doc) => doc.data()).toList();
          if (searchQuery.value.isNotEmpty) {
            return list
                .where(
                  (item) =>
                      item['orderId'].toString().contains(searchQuery.value) ||
                      item['userName'].toString().contains(searchQuery.value),
                )
                .toList();
          }
          return list;
        });
  }*/

  void changeTab(String tab) => selectedTab.value = tab;
  void updateSearch(String query) => searchQuery.value = query;

  void showConfirmRefundDialog(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final TextEditingController refController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    // متغير لحالة التحميل داخل الدايلوج
    RxBool isLoading = false.obs;

    showDialog(
      context: context,
      barrierDismissible: false, // منع الإغلاق العشوائي أثناء المعالجة
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Iconsax.shield_tick, color: TColors.primary),
            const SizedBox(width: 10),
            const Text("تأكيد التحويل البنكي"),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("أنت على وشك تأكيد إرسال مبلغ:"),
              Text(
                "${data['amountToRefund']} ₪",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: TColors.success,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                "سيتم خصم هذا المبلغ من محفظة الزبون في التطبيق حالاً.",
                style: TextStyle(fontSize: 12, color: TColors.error),
              ),
              const SizedBox(height: 20),

              // حقل إدخال رقم المرجع البنكي
              TextFormField(
                controller: refController,
                validator: (val) => val!.isEmpty
                    ? "يرجى إدخال رقم العملية لتوثيق التحويل"
                    : null,
                decoration: const InputDecoration(
                  labelText: "رقم العملية (Reference)",
                  hintText: "مثال: REF-123456",
                  prefixIcon: Icon(Iconsax.document_text),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              "إلغاء",
              style: TextStyle(color: TColors.textSecondary),
            ),
          ),

          // زر التأكيد مع حالة التحميل
          Obx(
            () => ElevatedButton(
              onPressed: isLoading.value
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        isLoading.value = true;
                        try {
                          // استدعاء دالة Cloud Function v2
                          final result = await FirebaseFunctions.instance
                              .httpsCallable('confirmBankRefund')
                              .call({
                                'refundId': data['refundId'],
                                'transactionReference': refController.text
                                    .trim(),
                              });

                          if (result.data['success'] == true) {
                            Get.back(); // إغلاق الدايلوج
                            TLoaders.successSnackBar(
                              title: "تمت العملية",
                              message: "تم تحديث الأرصدة وإشعار الزبون بنجاح",
                            );
                          }
                        } catch (e) {
                          TLoaders.errorSnackBar(
                            title: "خطأ في العملية",
                            message: e.toString(),
                          );
                        } finally {
                          isLoading.value = false;
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.black,
                padding: const EdgeInsets.symmetric(horizontal: 25),
              ),
              child: isLoading.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text("تأكيد وإرسال"),
            ),
          ),
        ],
      ),
    );
  }
}
