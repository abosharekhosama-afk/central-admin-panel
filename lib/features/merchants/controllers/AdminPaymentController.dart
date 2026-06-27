import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/popups/full_screen_loader.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class AdminPaymentController extends GetxController {
  static AdminPaymentController get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final ScrollController scrollController = ScrollController();

  // متغيرات الـ State
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var hasMoreData = true.obs;
  var paymentRequests = <Map<String, dynamic>>[].obs;

  // الاحتفاظ بآخر مستند تم جلبة لعمل Pagination
  DocumentSnapshot? _lastDocument;
  final int _documentLimit = 10;

  // متغير الفلترة النشط (all, pending, approved, rejected)
  var activeFilter = "pending".obs;

  @override
  void onInit() {
    super.onInit();
    // جلب الدفعة الأولى عند التشغيل
    fetchFirstPage();

    // ربط مستشعر التمرير لطلب المزيد تلقائياً عند الوصول للنهاية
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        fetchNextPage();
      }
    });
  }

  // 1. جلب الدفعة الأولى (أول 10 طلبات)
  Future<void> fetchFirstPage() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;
      hasMoreData.value = true;
      _lastDocument = null;

      Query query = _db
          .collection('PaymentRequests')
          .orderBy('createdAt', descending: true)
          .limit(_documentLimit);

      // ملاحظة: إذا كنت تريد الفلترة مباشرة من قواعد البيانات (Server-side filtering)، يمكنك تفعيل السطر التالي:
      // if (activeFilter.value != "all") query = query.where('status', isEqualTo: activeFilter.value);

      final querySnapshot = await query.get();

      if (querySnapshot.docs.isNotEmpty) {
        _lastDocument = querySnapshot.docs.last;
        paymentRequests.value = querySnapshot.docs.map((doc) {
          var data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();

        // إذا كان عدد العناصر أقل من الحد الليميت، فهذا يعني انتهاء البيانات
        if (querySnapshot.docs.length < _documentLimit) {
          hasMoreData.value = false;
        }
      } else {
        paymentRequests.clear();
        hasMoreData.value = false;
      }
    } catch (error) {
      TLoaders.errorSnackBar(title: "خطأ في الجلب", message: error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // 2. جلب الدفعة التالية (10 طلبات أخرى عند السحب لأسفل)
  Future<void> fetchNextPage() async {
    if (isLoadingMore.value || !hasMoreData.value || _lastDocument == null)
      return;

    try {
      isLoadingMore.value = true;

      Query query = _db
          .collection('PaymentRequests')
          .orderBy('createdAt', descending: true)
          .startAfterDocument(_lastDocument!)
          .limit(_documentLimit);

      // if (activeFilter.value != "all") query = query.where('status', isEqualTo: activeFilter.value);

      final querySnapshot = await query.get();

      if (querySnapshot.docs.isNotEmpty) {
        _lastDocument = querySnapshot.docs.last;

        final newRequests = querySnapshot.docs.map((doc) {
          var data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();

        paymentRequests.addAll(newRequests);

        if (querySnapshot.docs.length < _documentLimit) {
          hasMoreData.value = false;
        }
      } else {
        hasMoreData.value = false;
      }
    } catch (error) {
      TLoaders.errorSnackBar(
        title: "خطأ أثناء تحميل المزيد",
        message: error.toString(),
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  // دالة لتحديث البيانات يدوياً (Swipe to Refresh) أو عند تغيير الفلتر
  Future<void> refreshData() async {
    await fetchFirstPage();
  }

  // تغيير الفلتر وتحديث القائمة بناءً عليه
  void changeFilter(String filter) {
    activeFilter.value = filter;
    // إذا كنت تفضل الفلترة من السيرفر مباشرة، استدعي refreshData() هنا.
    // أما إذا كنت تفضل الفلترة محلياً (Client-side) اتركها كما هي لتعتمد على filteredRequests أدناه.
  }

  // قائمة الطلبات المفلترة لحظياً محلياً (Client-side Filter)
  List<Map<String, dynamic>> get filteredRequests {
    if (activeFilter.value == "all") return paymentRequests;
    return paymentRequests
        .where((req) => req['status'] == activeFilter.value)
        .toList();
  }

  // ======================================================================
  // دالة اتخاذ القرار المحدثة بالكامل بناءً على (الخيار الثاني) وقواعد الـ Rules الجديدة
  // ======================================================================
  Future<void> resolvePaymentRequest({
    required String requestId,
    required String orderId,
    required bool isApproved,
  }) async {
    try {
      TFullScreenLoader(); // تشغيل لودر الحجب الكامل
      final WriteBatch batch = _db.batch();

      final DocumentReference requestRef = _db
          .collection('PaymentRequests')
          .doc(requestId);
      final DocumentReference orderRef = _db.collection('Orders').doc(orderId);

      // 1. تحديث حالة مستند طلب التحقق من الدفع نفسه
      final String finalRequestStatus = isApproved ? 'approved' : 'rejected';
      batch.update(requestRef, {'status': finalRequestStatus});

      // 2. تطبيق المنطق الجديد (الخيار الثاني): تحديث حقل PaymentStatus الخاص بالطلب
      // 🔒 حقل Status اللوجستي محمي بالقواعد ولا نقوم بتعديله هنا، الأدمن أو السيرفر يعدله بشكل منفصل لاحقاً
      final String finalPaymentStatus = isApproved ? 'paid' : 'unpaid';
      final String finalStatus = isApproved
          ? OrderStatus.pending.name
          : OrderStatus.pendingPayment.name;

      batch.update(orderRef, {'PaymentStatus': finalPaymentStatus});
      if (isApproved) batch.update(orderRef, {'Status': finalStatus});

      // تنفيذ الـ Batch دفعة واحدة
      await batch.commit();

      // تحديث الحالة محلياً في القائمة فوراً لكي تنعكس في الـ UI دون الحاجة لإعادة جلب كامل من السيرفر
      final index = paymentRequests.indexWhere((req) => req['id'] == requestId);
      if (index != -1) {
        paymentRequests[index]['status'] = finalRequestStatus;
        paymentRequests.refresh(); // تنبيه GetX لتحديث واجهة المستخدم
      }

      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: isApproved ? "تم قبول الدفع" : "تم رفض الدفع",
        message: isApproved
            ? "تأكدت الحوالة بنجاح، وتم تحويل حالة دفع الطلب إلى (مدفوع)."
            : "تم رفض الإيصال، وأعيدت حالة دفع الطلب إلى (غير مدفوع).",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "فشل تحديث الحالة", message: e.toString());
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}







/*
class AdminPaymentController extends GetxController {
  static AdminPaymentController get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  var isLoading = false.obs;
  var paymentRequests = <Map<String, dynamic>>[].obs;

  // متغير الفلترة النشط (all, pending, approved, rejected)
  var activeFilter = "pending".obs;

  @override
  void onInit() {
    super.onInit();
    fetchPaymentRequests();
  }

  // جلب الطلبات بإنصات حي (Realtime Stream) لتحديث الشاشة فوراً عند دخول أي إيصال جديد
  void fetchPaymentRequests() {
    isLoading.value = true;
    _db
        .collection('PaymentRequests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            paymentRequests.value = snapshot.docs.map((doc) {
              var data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList();
            isLoading.value = false;
          },
          onError: (error) {
            isLoading.value = false;
            TLoaders.errorSnackBar(
              title: "خطأ في الجلب",
              message: error.toString(),
            );
          },
        );
  }

  // قائمة الطلبات المفلترة لحظياً بناءً على اختيار الآدمن
  List<Map<String, dynamic>> get filteredRequests {
    if (activeFilter.value == "all") return paymentRequests;
    return paymentRequests
        .where((req) => req['status'] == activeFilter.value)
        .toList();
  }

  // دالة اتخاذ القرار (قبول / رفض الحوالة البنكية)
  Future<void> resolvePaymentRequest({
    required String requestId,
    required String orderId,
    required bool isApproved,
  }) async {
    try {
      TFullScreenLoader();
      final WriteBatch batch = _db.batch();

      final DocumentReference requestRef = _db
          .collection('PaymentRequests')
          .doc(requestId);
      final DocumentReference orderRef = _db.collection('Orders').doc(orderId);

      final String finalStatus = isApproved ? 'approved' : 'rejected';
      // إذا تمت الموافقة تتحول حالة الطلب الأصلي إلى processing (قيد التجهيز من المتاجر)، وإذا رُفض يعود بانتظار الدفع
      final OrderStatus finalOrderStatus = isApproved
          ? OrderStatus.pending
          : OrderStatus.pendingPayment;

      batch.update(requestRef, {'status': finalStatus});
      batch.update(orderRef, {'Status': finalOrderStatus.name});

      await batch.commit();
      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: isApproved ? "تم قبول الدفع" : "تم رفض الدفع",
        message: isApproved
            ? "تم تفعيل الطلب ونقله لقسم التجهيز بنجاح."
            : "تم رفض الحوالة وإرجاع الطلب لحالة انتظار الدفع.",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "فشل تحديث الحالة", message: e.toString());
    }
  }
}
*/