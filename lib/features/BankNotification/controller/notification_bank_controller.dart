import 'package:admin_store_app/data/repositories/notification_repository.dart';
import 'package:admin_store_app/features/BankNotification/model/FailedNotificationModel.dart';
import 'package:admin_store_app/features/BankNotification/model/UnmatchedPaymentModel.dart';
import 'package:admin_store_app/features/BankNotification/model/UserTransactionModel.dart';
import 'package:admin_store_app/features/orders/models/order_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// تأكد من تعريف الـ Enum الخاص بك في المشروع لتغطية الحالات الثلاث الرئيسية
enum OperationType { success, unmatched, failed }

enum TransactionTypeInfo {
  autoConfirmedUniqueWithName,
  autoConfirmedFuzzy,
  manualConfirmed,
  unmatchedAmount,
  unmatchedSenderName,
  manualReview,
  missingAmount,
  systemError,
}

class NotificationController extends GetxController {
  final NotificationRepository _repository = NotificationRepository();
  final ScrollController scrollController = ScrollController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // 1. القوائم المنفصلة المعزولة بالـ Types الجديدة
  final RxList<UserTransactionModel> successList = <UserTransactionModel>[].obs;
  final RxList<UnmatchedPaymentModel> unmatchedList =
      <UnmatchedPaymentModel>[].obs;
  final RxList<FailedNotificationModel> failedList =
      <FailedNotificationModel>[].obs;

  // التبويب النشط حالياً (الافتراضي: العمليات الناجحة)
  final Rx<OperationType> currentFilter = OperationType.success.obs;
  final RxBool isLoading = false.obs;

  // تتبع مستند التوقف (Last Document) لكل كولكشن بشكل مستقل
  DocumentSnapshot? _lastSuccessDoc;
  DocumentSnapshot? _lastUnmatchedDoc;
  DocumentSnapshot? _lastFailedDoc;

  // تتبع حالة انتهاء البيانات في السيرفر لكل قسم
  final RxBool hasMoreSuccess = true.obs;
  final RxBool hasMoreUnmatched = true.obs;
  final RxBool hasMoreFailed = true.obs;

  // الفلتر التفصيلي المختار (يبدأ بالتأكيد الآلي كافتراضي)
  final Rx<TransactionTypeInfo> currentSubFilter =
      TransactionTypeInfo.autoConfirmedUniqueWithName.obs;
  // تتبع العمليات المفتوحة باستخدام الـ ID الخاص بالمعاملة
  var expandedTransactionIds = <String>{}.obs;

  // الخريطة السحرية: لحفظ الطلبات المجلوبة محلياً لمنع تكرار القراءة لقاعدة البيانات
  // Key: orderId (المعرف الموجود في الترانزأكشن), Value: OrderModel
  var fetchedOrders = <String, OrderModel>{}.obs;

  // تتبع حالات التحميل لكل طلب بشكل مستقل
  var loadingOrders = <String, bool>{}.obs;
  @override
  void onInit() {
    super.onInit();
    // جلب الدفعة الأولى (20 مستند) للتبويب الافتراضي الأول
    fetchDataForCurrentFilter(isInitial: true);

    // مستشعر حركة اليد (Scroll Listener) لطلب بيانات إضافية عند الاقتراب من النهاية بـ 200 بيكسل
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        fetchDataForCurrentFilter(isInitial: false);
      }
    });
  }

  // دالة لتبديل حالة الكارت بين الفتح والإغلاق
  void toggleTransactionExpansion(String transactionId, String? orderId) async {
    if (expandedTransactionIds.contains(transactionId)) {
      expandedTransactionIds.remove(transactionId);
    } else {
      expandedTransactionIds.add(transactionId);

      // إذا كان هناك معرف طلب ولم نقم بجلبه مسبقاً، نجابه الآن
      if (orderId != null &&
          orderId.isNotEmpty &&
          !fetchedOrders.containsKey(orderId)) {
        await fetchOrderById(orderId);
      }
    }
  }

  // 🌟 الدالة المطلوبة لجلب مستند الـ Order بناءً على معرفه
  Future<void> fetchOrderById(String orderId) async {
    try {
      loadingOrders[orderId] = true; // بدء التحميل

      final docSnapshot = await _db
          .collection(
            OrderModel.getOrderCollectionName,
          ) // يقرأ 'Orders' تلقائياً من الموديل لديك
          .doc(orderId)
          .get();

      if (docSnapshot.exists && docSnapshot.data() != null) {
        // تحويل المستند إلى كائن OrderModel وحفظه في الـ Map
        fetchedOrders[orderId] = OrderModel.fromMap(
          docSnapshot.data()!,
          docId: docSnapshot.id,
        );
      } else {
        print("⚠️ مستند الطلب رقم #$orderId غير موجود في الكولكشن.");
      }
    } catch (e) {
      print("❌ خطأ أثناء جلب مستند الطلب #$orderId: $e");
    } finally {
      loadingOrders[orderId] = false; // إنهاء التحميل
    }
  }

  // دالة تغيير التبويب من واجهة الـ UI
  /*void changeFilter(OperationType type) {
    currentFilter.value = type;
    // إذا انتقل الـ Admin لقسم فارغ تماماً ولم يتم جلب بياناته سابقاً، نطلب شحنته الأولى فوراً
    if (_isCurrentListEmpty()) {
      fetchDataForCurrentFilter(isInitial: true);
    }
  }*/

  // دالة تغيير التبويب الرئيسي
  void changeFilter(OperationType type) {
    if (currentFilter.value == type) return;

    currentFilter.value = type;
    // عند تغيير الفلتر الرئيسي، نظف المؤشرات القديمة واجلب بيانات جديدة تابعة للقسم
    _resetPagination(type);
    fetchDataForCurrentFilter(isInitial: true);
  }

  // دالة ذكية لتحديد القائمة الأصلية وحالة الـ "hasMore" بناءً على الفلتر التفصيلي المختار
  /*
  void setSubFilter(TransactionTypeInfo type) {
    currentSubFilter.value = type;

    // ربط الفلتر التفصيلي بالـ OperationType الرئيسي لضمان جلب البيانات من الكولكشن الصحيح
    if (type == TransactionTypeInfo.autoConfirmedUniqueWithName ||
        type == TransactionTypeInfo.autoConfirmedFuzzy) {
      currentFilter.value = OperationType.success;
    } else if (type == TransactionTypeInfo.systemError ||
        type == TransactionTypeInfo.missingAmount) {
      currentFilter.value = OperationType.failed;
    } else {
      currentFilter.value = OperationType.unmatched;
    }

    // إذا كانت القائمة المستهدفة فارغة، نجلب شحنتها الأولى فوراً
    if (_isCurrentListEmpty()) {
      fetchDataForCurrentFilter(isInitial: true);
    }
  }
*/

  // دالة تحديد الفلتر التفصيلي (Sub-Chips)
  void setSubFilter(TransactionTypeInfo type) {
    if (currentSubFilter.value == type) return;

    currentSubFilter.value = type;

    // ربط الفلتر التفصيلي بالقسم الرئيسي المناسب له
    if (type == TransactionTypeInfo.autoConfirmedUniqueWithName ||
        type == TransactionTypeInfo.autoConfirmedFuzzy ||
        type == TransactionTypeInfo.manualConfirmed) {
      currentFilter.value = OperationType.success;
    } else if (type == TransactionTypeInfo.systemError ||
        type == TransactionTypeInfo.missingAmount) {
      currentFilter.value = OperationType.failed;
    } else {
      currentFilter.value = OperationType.unmatched;
    }

    // 🟢 الحل هنا: عمل ريست للمؤشرات وإعادة الجلب من السيرفر لضمان ظهور المستندات التابعة لهذا الفلتر بالتحديد
    _resetPagination(currentFilter.value);
    fetchDataForCurrentFilter(isInitial: true);
  }

  // دالة مساعدة لتنظيف مؤشرات الصفحات عند الانتقال بين الفلاتر
  void _resetPagination(OperationType type) {
    switch (type) {
      case OperationType.success:
        _lastSuccessDoc = null;
        hasMoreSuccess.value = true;
        successList.clear();
        break;
      case OperationType.unmatched:
        _lastUnmatchedDoc = null;
        hasMoreUnmatched.value = true;
        unmatchedList.clear();
        break;
      case OperationType.failed:
        _lastFailedDoc = null;
        hasMoreFailed.value = true;
        failedList.clear();
        break;
    }
  }

  // الدالة المحورية لجلب البيانات وإدارتها ديناميكياً
  Future<void> fetchDataForCurrentFilter({required bool isInitial}) async {
    // منع الطلب في حال كان جاري التحميل، أو انقطعت البيانات في السيرفر لهذا القسم
    if (isLoading.value || (!isInitial && !_getCurrentHasMore())) return;

    isLoading.value = true;
    int limitToFetch = isInitial ? 20 : 10; // 20 للمرة الأولى، و 10 عند التمرير

    try {
      switch (currentFilter.value) {
        case OperationType.success:
          final result = await _repository.getSuccessTransactionsPage(
            lastDocument: _lastSuccessDoc,
            limit: limitToFetch,
          );
          _lastSuccessDoc = result.lastDoc;
          if (result.items.isEmpty) {
            hasMoreSuccess.value = false;
          } else {
            if (isInitial)
              successList.assignAll(result.items);
            else
              successList.addAll(result.items);
          }
          break;

        case OperationType.unmatched:
          final result = await _repository.getUnmatchedPage(
            lastDocument: _lastUnmatchedDoc,
            limit: limitToFetch,
          );
          _lastUnmatchedDoc = result.lastDoc;
          if (result.items.isEmpty) {
            hasMoreUnmatched.value = false;
          } else {
            if (isInitial)
              unmatchedList.assignAll(result.items);
            else
              unmatchedList.addAll(result.items);
          }
          break;

        case OperationType.failed:
          final result = await _repository.getFailedPage(
            lastDocument: _lastFailedDoc,
            limit: limitToFetch,
          );
          _lastFailedDoc = result.lastDoc;
          if (result.items.isEmpty) {
            hasMoreFailed.value = false;
          } else {
            if (isInitial)
              failedList.assignAll(result.items);
            else
              failedList.addAll(result.items);
          }
          break;
      }
    } catch (e) {
      print("❌ خطأ بالكنترولر أثناء جلب البيانات: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // دالة تحديث القسم الحالي بالسحب لأسفل (Pull to Refresh)
  Future<void> refreshCurrentFilter() async {
    switch (currentFilter.value) {
      case OperationType.success:
        successList.clear();
        _lastSuccessDoc = null;
        hasMoreSuccess.value = true;
        break;
      case OperationType.unmatched:
        unmatchedList.clear();
        _lastUnmatchedDoc = null;
        hasMoreUnmatched.value = true;
        break;
      case OperationType.failed:
        failedList.clear();
        _lastFailedDoc = null;
        hasMoreFailed.value = true;
        break;
    }
    await fetchDataForCurrentFilter(isInitial: true);
  }

  // دوال مساعدة خاصة بالكنترولر لإدارة التبويبات بسلاسة
  bool _isCurrentListEmpty() {
    switch (currentFilter.value) {
      case OperationType.success:
        return successList.isEmpty;
      case OperationType.unmatched:
        return unmatchedList.isEmpty;
      case OperationType.failed:
        return failedList.isEmpty;
    }
  }

  bool _getCurrentHasMore() {
    switch (currentFilter.value) {
      case OperationType.success:
        return hasMoreSuccess.value;
      case OperationType.unmatched:
        return hasMoreUnmatched.value;
      case OperationType.failed:
        return hasMoreFailed.value;
    }
  }

  // داخل NotificationController

  // أضف هذه الدالة داخل كلاس NotificationController الخاص بك
  Future<void> searchAndMatchOrder({
    required String unmatchedDocId, // معرف المستند المعلق لحذفه عند التأكيد
    required double bankAmount, // المبلغ القادم من إشعار البنك
    required String bankSenderName, // الاسم القادم من إشعار البنك
    required String bankTextRow,
  }) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      // عرض مؤشر تحميل منبثق للمستخدم أثناء تواصل السيرفر
      Get.dialog(
        const Center(child: CircularProgressIndicator(color: Colors.blue)),
        barrierDismissible: false,
      );

      // الاستعلام الذكي بناءً على حقول مستند الأوردر الخاص بك
      final querySnapshot = await firestore
          .collection(OrderModel.getOrderCollectionName)
          .where(
            OrderModel.getStatus,
            whereIn: [
              OrderStatus.pendingPayment.name,
              OrderStatus.cancelled.name,
            ],
          )
          .where(OrderModel.getBankRequiredAmount, isEqualTo: bankAmount)
          .get();
      //.where(OrderModel.getSenderName, isEqualTo: bankSenderName.trim())
      Get.back(); // إغلاق مؤشر التحميل (Dialog) بعد انتهاء الجلب

      if (querySnapshot.docs.isEmpty) {
        // في حال عدم وجود تطابق تام، نعرض رسالة تنبيهية جذابة للمستخدم
        _showNoResultsBottomSheet(bankSenderName, bankAmount);
        return;
      }

      // إذا وُجدت طلبات متطابقة، نقوم بفتح نافذة العرض العصرية
      _showMatchedOrdersBottomSheet(
        unmatchedDocId: unmatchedDocId,
        docs: querySnapshot.docs,
        bankSenderName: bankSenderName,
        bankAmount: bankAmount,
        bankTextRow: bankTextRow,
      );
    } catch (e) {
      Get.back(); // إغلاق الديالوج في حال حدوث كراش غير متوقع
      print("❌ خطأ أثناء البحث الذكي عن الطلب: $e");
      Get.snackbar(
        "خطأ في النظام",
        "تعذر إتمام عملية البحث التلقائي، يرجى التحقق من الفهارس المركبة.",
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // 1. واجهة عرض الطلبات المتطابقة بنجاح
  void _showMatchedOrdersBottomSheet({
    required String bankSenderName,
    required double bankAmount,
    required String bankTextRow,
    required String unmatchedDocId,
    required List<QueryDocumentSnapshot> docs,
  }) {
    // متغير من GetX لمتابعة حالة زر الفلترة (هل هي مفعلة أم لا)
    final RxBool isFilterActive = false.obs;

    Get.bottomSheet(
      // استخدام Obx لكي تتحدث الواجهة ديناميكياً عند الضغط على زر الفلترة
      Obx(() {
        // 1. تصفية القائمة محلياً بناءً على حالة الزر
        List<QueryDocumentSnapshot> filteredDocs = docs;

        if (isFilterActive.value) {
          filteredDocs = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final String senderName = (data[OrderModel.getSenderName] ?? '')
                .toString()
                .toLowerCase()
                .trim();
            final String bankName = bankSenderName.toLowerCase().trim();

            // الفلترة الذكية: تطابق احتواائي أو نسبة تشابه (يمكنك دمج دالة الـ 20% خطأ هنا)
            return senderName.contains(bankName) ||
                bankName.contains(senderName);
          }).toList();
        }

        return Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.85),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F5).withOpacity(0.95),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withOpacity(0.4)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // مقبض السحب العلوي للشكل الجمالي
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    // الصف العلوي يحتوي على العنوان + أيقونة الفلترة الجديدة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.gpp_good_rounded,
                              color: Colors.green,
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isFilterActive.value
                                  ? "المتطابقة اسمياً: (${filteredDocs.length}) طلب"
                                  : "تم العثور على (${docs.length}) طلب متطابق",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),

                        // 🌟 أيقونة الفلترة الذكية الجديدة
                        IconButton(
                          tooltip: "تصفية حسب تطابق الاسم",
                          icon: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isFilterActive.value
                                  ? Colors.blueAccent.withOpacity(0.15)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isFilterActive.value
                                    ? Colors.blueAccent
                                    : Colors.grey[300]!,
                              ),
                            ),
                            child: Icon(
                              isFilterActive.value
                                  ? Icons.filter_alt_rounded
                                  : Icons.filter_alt_off_rounded,
                              color: isFilterActive.value
                                  ? Colors.blueAccent
                                  : Colors.grey[600],
                              size: 20,
                            ),
                          ),
                          onPressed: () {
                            // عكس حالة الفلترة عند الضغط
                            isFilterActive.value = !isFilterActive.value;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildInfoRow(
                      Icons.local_offer_rounded,
                      "بيانات البنك:",
                      "$bankAmount | $bankSenderName شيكل",
                    ),
                  ],
                ),
              ),
              const Divider(thickness: 0.5),

              // عرض القائمة المفلترة أو رسالة في حال عدم وجود نتائج
              filteredDocs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "لا توجد طلبات متطابقة مع الاسم: $bankSenderName",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: filteredDocs.length,
                        itemBuilder: (context, index) {
                          final orderDataMap =
                              filteredDocs[index].data()
                                  as Map<String, dynamic>;
                          final orderDocId = filteredDocs[index].id;
                          OrderModel orderData = OrderModel.fromMap(
                            orderDataMap,
                            docId: orderDocId,
                          );

                          final String id = orderData.id;
                          final double totalAmount =
                              (orderData.totalAmount as num?)?.toDouble() ??
                              0.0;
                          final String senderName = orderData.senderName;
                          final String userId = orderData.userId;
                          final String deliveryCode = orderData.deliveryCode;

                          final addressMap = orderData.address;
                          final String fullAddress = addressMap != null
                              ? "${addressMap.city} - ${addressMap.district} (${addressMap.address})"
                              : "لا يوجد عنوان مسجل";

                          final timestamp = orderData.orderDate;
                          final String formattedDate = timestamp != null
                              ? DateFormat(
                                  'yyyy-MM-dd | hh:mm a',
                                ).format(timestamp)
                              : 'تاريخ غير معروف';

                          //ตรวจสอบ ความถูกต้อง لمعرفة هل هذا الكارد مطابق تماماً للاسم لتمييزه بصرياً
                          final bool isNameMatched = senderName
                              .toLowerCase()
                              .trim()
                              .contains(bankSenderName.toLowerCase().trim());

                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(24),
                              // إضافة إطار أخضر خفيف جداً إذا كان الاسم متطابق لسهولة التعرف عليه بعين المشرف
                              border: Border.all(
                                color: isNameMatched
                                    ? Colors.green.withOpacity(0.5)
                                    : Colors.white,
                                width: isNameMatched ? 1.5 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "رقم الطلب: #$id",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        if (isNameMatched) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green[50],
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              "اسم متطابق",
                                              style: TextStyle(
                                                color: Colors.green[700],
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      "$totalAmount ILS",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: TColors.primary,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                _buildInfoRow(
                                  Icons.person,
                                  "المرسل المصرح به:",
                                  senderName,
                                ),
                                _buildInfoRow(
                                  Icons.location_on,
                                  "عنوان التوصيل:",
                                  fullAddress,
                                ),
                                _buildInfoRow(
                                  Icons.vpn_key,
                                  "رمز التسليم الخاص:",
                                  deliveryCode,
                                ),
                                _buildInfoRow(
                                  Icons.access_time_filled,
                                  "تاريخ الطلب:",
                                  formattedDate,
                                ),
                                const Divider(height: 24, thickness: 0.6),

                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      showModernConfirmationDialog(
                                        id: id,
                                        userId: userId,
                                        bankAmount: bankAmount,
                                        bankTextRow: bankTextRow,
                                        onConfirm: () async {
                                          // إظهار مؤشر تحميل هنا إذا أردت
                                          bool isSuccess = await _repository
                                              .verifyOrderViaCloudFunction(
                                                unmatchedDocId: unmatchedDocId,
                                                orderId: id,
                                                userId: userId,
                                                amountFromBank: bankAmount,
                                                bankTextRow: bankTextRow,
                                              );

                                          if (isSuccess) {
                                            Get.back(); // إغلاق الدايلوج
                                            Get.back(); // إغلاق البوتوم شيت لتحديث الواجهة الخلفية
                                            Get.snackbar(
                                              "تم بنجاح",
                                              "تم اعتماد الطلب يدوياً وتحديث البيانات",
                                              snackPosition:
                                                  SnackPosition.BOTTOM,
                                              backgroundColor: Colors.green,
                                              colorText: Colors.white,
                                            );
                                          } else {
                                            Get.snackbar(
                                              "فشلت العملية",
                                              "حدث خطأ ما أثناء معالجة الطلب على السيرفر",
                                              snackPosition:
                                                  SnackPosition.BOTTOM,
                                              backgroundColor: Colors.red,
                                              colorText: Colors.white,
                                            );
                                          }
                                        },
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      "تأكيد واعتماد المعاملة فوراً",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green[600],
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  /*
  void _showMatchedOrdersBottomSheet({
    required String bankSenderName,
    required double bankAmount,
    required String bankTextRow,
    required String unmatchedDocId,
    required List<QueryDocumentSnapshot> docs,
  }) {
    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.85),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F2F5).withOpacity(0.95),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white.withOpacity(0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // مقبض السحب العلوي للشكل الجمالي
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 5,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.gpp_good_rounded,
                        color: Colors.green,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "تم العثور على (${docs.length}) طلب متطابق",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildInfoRow(
                    Icons.local_offer_rounded,
                    "بيانات البنك:",
                    "$bankSenderName  $bankAmount",
                  ),
                ],
              ),
            ),
            const Divider(thickness: 0.5),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final orderDataMap =
                      docs[index].data() as Map<String, dynamic>;
                  final orderDocId = docs[index].id;
                  OrderModel orderData = OrderModel.fromMap(
                    orderDataMap,
                    docId: orderDocId,
                  );

                  // استخراج البيانات الآمنة حسب ملفك المعطى
                  final String id = orderData.id;
                  final double totalAmount =
                      (orderData.totalAmount as num?)?.toDouble() ?? 0.0;
                  final String senderName = orderData.senderName ?? 'مجهول';
                  final String userId = orderData.userId ?? '';
                  final String deliveryCode = orderData.deliveryCode ?? '---';

                  // معالجة الخريطة الداخلية للعنوان (Address Map)
                  final addressMap = orderData.address;
                  final String fullAddress = addressMap != null
                      ? "${addressMap.city ?? ''} - ${addressMap.district ?? ''} (${addressMap.address ?? ''})"
                      : "لا يوجد عنوان مسجل";

                  final timestamp = orderData.orderDate;
                  final String formattedDate = timestamp != null
                      ? DateFormat('yyyy-MM-dd | hh:mm a').format(timestamp)
                      : 'تاريخ غير معروف';

                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "رقم الطلب: #$id",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              "$totalAmount ILS",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildInfoRow(
                          Icons.person,
                          "المرسل المصرح به:",
                          senderName,
                        ),
                        _buildInfoRow(
                          Icons.location_on,
                          "عنوان التوصيل:",
                          fullAddress,
                        ),
                        _buildInfoRow(
                          Icons.vpn_key,
                          "رمز التسليم الخاص:",
                          deliveryCode,
                        ),
                        _buildInfoRow(
                          Icons.access_time_filled,
                          "تاريخ الطلب:",
                          formattedDate,
                        ),
                        const Divider(height: 24, thickness: 0.6),

                        // زر التفعيل الفوري العصري ذو التغذية الراجعة اللمسية
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // استدعاء ديلوج التأكيد الحديث قبل التنفيذ المباشر
                              showModernConfirmationDialog(
                                id: id,
                                userId: userId,
                                bankAmount: bankAmount,
                                bankTextRow: bankTextRow,
                                onConfirm: () {
                                  // الكود الخاص بك للتحديث ينفذ هنا فقط في حال ضغط "نعم، اعتمد"
                                  _repository.verifyOrderDirectlyInFirestore(
                                    orderId: id,
                                    userId: userId,
                                    amountFromBank: bankAmount,
                                    matchReason:
                                        "تطابق مباشر من خلال واجهة الإدارة بعد العثور على طلب مطابق في قاعدة البيانات.",
                                    transactionType: 'manual_confirmed',
                                    text: bankTextRow,
                                  );
                                },
                              );
                            },
                            icon: const Icon(
                              Icons.check_circle_outline,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "تأكيد واعتماد المعاملة فوراً",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[600],
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
*/
  void showModernConfirmationDialog({
    required String id,
    required String userId,
    required double bankAmount,
    required String bankTextRow,
    required Function onConfirm, // لتمرير دالة التحديث بعد التأكيد
  }) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // حواف دائرية عصرية
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // ليأخذ الـ Dialog حجم المحتوى فقط
            children: [
              // أيقونة توضيحية دائرية في الأعلى
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber[50], // خلفية خفيفة هادئة للتنبيه
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 40,
                  color: Colors.amber[800],
                ),
              ),
              const SizedBox(height: 20),

              // عنوان الحوار
              const Text(
                "تأكيد الاعتماد اليدوي",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 12),

              // نص المحتوى مع تفاصيل واضحة للمشرف
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    height: 1.5,
                    fontFamily: 'Tajawal',
                  ), // ضع خط تطبيقك هنا
                  children: [
                    const TextSpan(
                      text: "هل أنت متأكد من رغبتك في اعتماد الطلب رقم ",
                    ),
                    TextSpan(
                      text: "#$id\n",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const TextSpan(text: "بمبلغ مالي وقدره "),
                    TextSpan(
                      text: "$bankAmount شيكل ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                        fontSize: 15,
                      ),
                    ),
                    const TextSpan(
                      text:
                          "يدوياً؟ هذا الإجراء سيقوم بتحديث الحساب وإرسال إشعار فوري للعميل.",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // أزرار التحكم (تأكيد / تراجع) مرتبة بشكل أفقي أنيق
              Row(
                children: [
                  // زر التراجع
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(), // إغلاق الديلوج فقط
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "إلغاء",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // زر التأكيد والاعتماد الفوري
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back(); // إغلاق الديلوج أولاً
                        onConfirm(); // تنفيذ عملية الـ Firebase
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600],
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "نعم، اعتمد",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible:
          false, // يمنع إغلاق الديلوج بالضغط خارج المساحة البيضاء لأمان أكثر
    );
  }

  // 2. واجهة في حال عدم العثور على نتائج متطابقة
  void _showNoResultsBottomSheet(String bankSenderName, double amount) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Colors.amber,
              size: 56,
            ),
            const SizedBox(height: 16),
            const Text(
              "لم نجد تطابقاً تلقائياً!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "لم يتم العثور على طلب معلق بقيمة ($amount ILS) يحمل اسم المرسل ($bankSenderName). يرجى مراجعة الدعم الفني أو تسويتها بشكل يدوي كامل.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                height: 1.5,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton(
                onPressed: () => Get.back(),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.grey[100],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "حسناً، فهمت",
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // سطر عرض المعلومات المشترك للمحافظة على نظافة الكود وهندسته
  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  TransactionTypeInfo parseType(String? type) {
    switch (type) {
      case 'auto_confirmed_unique_with_name':
        return TransactionTypeInfo.autoConfirmedUniqueWithName;
      case 'auto_confirmed_fuzzy':
        return TransactionTypeInfo.autoConfirmedFuzzy;
      case 'manual_confirmed':
        return TransactionTypeInfo.manualConfirmed;
      case 'unmatched_amount':
        return TransactionTypeInfo.unmatchedAmount;
      case 'unmatched_sender_name':
        return TransactionTypeInfo.unmatchedSenderName;
      case 'manual_review':
        return TransactionTypeInfo.manualReview;
      case 'MISSING_AMOUNT':
        return TransactionTypeInfo.missingAmount;
      case 'SYSTEM_ERROR':
        return TransactionTypeInfo.systemError;
      default:
        return TransactionTypeInfo.systemError;
    }
  }
}












/*
class NotificationController extends GetxController {
  final NotificationRepository _repository = NotificationRepository();

  // مصفوفات مراقبة لكل كولكشن على حدة
  final RxList<BankNotification> _unmatchedList = <BankNotification>[].obs;
  final RxList<BankNotification> _failedList = <BankNotification>[].obs;

  // متغيرات الحالة
  final Rx<NotificationType?> _currentFilter = Rx<NotificationType?>(null);
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _bindDataStreams();
  }

  void _bindDataStreams() {
    // ربط مباشر باستخدام GetX Streams
    _unmatchedList.bindStream(_repository.getUnmatchedStream());
    _failedList.bindStream(_repository.getFailedStream());

    // مراقبة التغييرات لإيقاف Loading عند وصول أول دفعة بيانات
    ever(_unmatchedList, (_) => isLoading.value = false);
    ever(_failedList, (_) => isLoading.value = false);
  }

  // دمج القائمتين وترتيبهما (Logic Layer)
  List<BankNotification> get _allNotifications {
    List<BankNotification> combined = [..._unmatchedList, ..._failedList];
    combined.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return combined;
  }

  // القائمة النهائية التي تظهر في الـ UI بعد الفلترة
  List<BankNotification> get filteredNotifications {
    if (_currentFilter.value == null) return _allNotifications;
    return _allNotifications
        .where((n) => n.type == _currentFilter.value)
        .toList();
  }

  // عمليات التحكم (Actions)
  void setFilter(NotificationType? type) => _currentFilter.value = type;

  NotificationType? get currentFilter => _currentFilter.value;

  Future<void> deleteNotification(String id) async {
    // منطق الحذف من Firestore هنا
    Get.snackbar(
      "تنبيه",
      "تم مسح السجل بنجاح",
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
*/