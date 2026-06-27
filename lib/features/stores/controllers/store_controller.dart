import 'package:admin_store_app/data/repositories/store_repository.dart';
import 'package:admin_store_app/data/services/finance_service.dart';
import 'package:admin_store_app/features/stores/models/transaction_type.dart';
import 'package:admin_store_app/features/stores/models/user_stor_model.dart';
import 'package:admin_store_app/features/stores/models/wallet_model.dart';
import 'package:admin_store_app/utils/constants/enums.dart'
    hide TransactionType;
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/popups/full_screen_loader.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class StoreController extends GetxController {
  static StoreController get instance => Get.find();
  final _db = FirebaseFirestore.instance;

  final repository = StoreRepository();
  final isLoading = false.obs;

  // قوائم البيانات
  RxList<StoreModel> allStores = <StoreModel>[].obs;
  RxList<StoreModel> filteredStores = <StoreModel>[].obs;

  final Rx<StoreModel> storeModel = StoreModel.empty().obs;
  final Rx<WalletModel> storeWallet = WalletModel().obs;
  final RxList<TransactionModel> storeTransactions = <TransactionModel>[].obs;

  final isVerificationLoading = false.obs;

  final commissionController = TextEditingController();

  var isStatusLoading = false.obs;
  var isCommissionLoading = false.obs;

  final transferAmountController = TextEditingController();
  // فلاتر
  final selectedStatus = "الكل".obs;
  // اتجاه التمرير لمنع أنيميشن الصعود
  var isScrollingDown = true.obs;
  @override
  void onInit() {
    fetchStores();
    super.onInit();
  }

  Future<void> fetchStores() async {
    try {
      isLoading.value = true;
      final stores = await repository.getAllStores();
      allStores.assignAll(stores);
      filteredStores.assignAll(stores);
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // فلترة المتاجر حسب الحالة
  void filterStores(String status) {
    selectedStatus.value = status;
    if (status == "الكل") {
      filteredStores.assignAll(allStores);
    } else {
      filteredStores.assignAll(
        allStores.where((store) => store.storeStatus.name == status).toList(),
      );
    }
  }

  // جلب بيانات المحفظة لمتجر معين
  Future<void> fetchStoreWallet(String storeId) async {
    try {
      // جلب بيانات المحفظة من مجموعة الفرعية داخل المتجر أو مجموعة مستقلة
      final walletDoc = await _db
          .collection("Stores")
          .doc(storeId)
          .collection("Wallet")
          .doc("Balance")
          .get();
      if (walletDoc.exists) {
        storeWallet.value = WalletModel.fromMap(walletDoc.data()!);
      }

      // جلب سجل العمليات
      final transactionsSnapshot = await _db
          .collection("Transactions")
          .where("storeId", isEqualTo: storeId)
          .orderBy("timestamp", descending: true)
          .limit(10)
          .get();

      storeTransactions.assignAll(
        transactionsSnapshot.docs
            .map(
              (doc) => TransactionModel(
                id: doc.id,
                storeId: doc['storeId'],
                orderId: doc['orderId'],
                amount: (doc['amount'] as num).toDouble(),
                type: TransactionType.values.firstWhere(
                  (e) => e.name == doc['type'],
                ),
                status: doc['status'],
                timestamp: (doc['timestamp'] as Timestamp).toDate(),
              ),
            )
            .toList(),
      );
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching wallet: $e");
      }
    }
  }

  Future<void> toggleVerification(StoreModel store) async {
    try {
      isVerificationLoading.value = true;

      // عكس الحالة الحالية للتوثيق
      final newStatus = !store.isVerified;

      await repository.updateVerificationStatus(store.storeId, newStatus);

      // تحديث القائمة محلياً ليعكس التغيير فوراً في الواجهة
      final index = allStores.indexWhere((s) => s.storeId == store.storeId);
      if (index != -1) {
        allStores[index] = store.copyWith(isVerified: newStatus);
        filterStores(selectedStatus.value); // إعادة تطبيق الفلتر الحالي
      }

      TLoaders.successSnackBar(
        title: newStatus ? 'تم التوثيق' : 'إلغاء التوثيق',
        message: newStatus
            ? 'تم توثيق المتجر بنجاح.'
            : 'تم سحب التوثيق من المتجر.',
      );

      // ملاحظة: هنا يمكنك استدعاء دالة إرسال إشعار FCM للتاجر
      // sendPushNotification(store.fcmToken, "تحديث الحساب", "تم توثيق حسابك بنجاح!");
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isVerificationLoading.value = false;
    }
  }

  Future<void> transferFundsToStore(StoreModel store) async {
    final amount = double.tryParse(transferAmountController.text) ?? 0.0;

    if (amount <= 0 || amount > (store.wallet.availableBalance ?? 0.0)) {
      TLoaders.errorSnackBar(
        title: 'مبلغ غير صالح',
        message: 'يرجى التأكد من المبلغ والرصيد المتاح',
      );
      return;
    }

    final service = Get.put(FinanceService());
    service.processStoreWithdrawal(
      storeId: store.storeId,
      amount: amount,
      bankDetails: {"type_of_bank": "POP", "no_of_bank": 0592263748},
      note: "عملية ارسال ارباح للتاجر",
    );
  }

  void _showSuccessDialog(double amount, String storeName) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Iconsax.tick_circle, color: Colors.green, size: 60),
              const SizedBox(height: 16),
              const Text(
                "تم التحويل بنجاح",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "تم إرسال مبلغ \$$amount إلى متجر $storeName بنجاح.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text("حسناً"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // تغيير نسبة العمولة
  Future<void> updateCommission(String storeId) async {
    try {
      isCommissionLoading.value = true;
      // هنا تضع منطق الـ Firebase Update
      // 1. قراءة النص وتنظيف الفراغات
      final commissionText = commissionController.text.trim();

      // 2. التحويل الآمن والذكي لمنع الانهيار إذا أدخل المستخدم نصاً عشوائياً أو تركه فارغاً
      final double? parsedCommission = double.tryParse(commissionText);
      if (parsedCommission == null) {
        TLoaders.errorSnackBar(
          title: 'خطأ في الإدخال',
          message: 'يرجى إدخال رقم صحيح لنسبة العمولة',
        );
        return;
      }

      // 3. تحديث الفايربيز باستخدام الرقم العشري الجاهز
      await StoreRepository.instance.updateCommissionRate(
        storeId,
        parsedCommission,
      );
      TFullScreenLoader.stopLoading();
      TLoaders.successSnackBar(
        title: 'تم بنجاح',
        message: 'تم تحديث نسبة العمولة',
      );
      // تحديث القائمة محلياً ليعكس التغيير فوراً في الواجهة
      final index = allStores.indexWhere((s) => s.storeId == storeId);
      if (index != -1) {
        allStores[index] = allStores[index].copyWith(
          commissionRate: parsedCommission,
        );
        filterStores(selectedStatus.value); // إعادة تطبيق الفلتر الحالي
      }
    } catch (e) {
      // 6. اصطياد أي خطأ غير متوقع وعرضه لمنع تجمد التطبيق
      TLoaders.errorSnackBar(title: 'أوه!', message: e.toString());
    } finally {
      isCommissionLoading.value = false;
    }
  }

  // داخل StoreController

  Future<void> updateStoreStatus(String storeId, StoreStatus newStatus) async {
    try {
      isStatusLoading.value = true;
      await repository.updateStoreStatus(storeId, newStatus.name);

      // تحديث محلي للواجهة (اختياري حسب الـ State Management)
      // store.status = newStatus;

      Get.back(); // إغلاق البوتم شيت
      TLoaders.successSnackBar(
        title: 'تم التحديث',
        message: 'حالة المتجر الآن: ${newStatus.name}',
      );
      // تحديث القائمة محلياً ليعكس التغيير فوراً في الواجهة
      final index = allStores.indexWhere((s) => s.storeId == storeId);
      if (index != -1) {
        allStores[index] = allStores[index].copyWith(storeStatus: newStatus);
        filterStores(selectedStatus.value); // إعادة تطبيق الفلتر الحالي
      }
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isStatusLoading.value = false;
    }
  }

  // دالة نسخ النص
  void copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    TLoaders.customToast(message: 'تم نسخ المعرف إلى الحافظة');
  }
}
