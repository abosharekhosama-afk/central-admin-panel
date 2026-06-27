import 'package:admin_store_app/features/BankNotification/model/FailedNotificationModel.dart';
import 'package:admin_store_app/features/BankNotification/model/UnmatchedPaymentModel.dart';
import 'package:admin_store_app/features/BankNotification/model/UserTransactionModel.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

// كلاس مساعد لتمرير البيانات مع مستند التوقف للكنترولر
class RepoResult<T> {
  final List<T> items;
  final DocumentSnapshot? lastDoc;
  RepoResult({required this.items, this.lastDoc});
}

class NotificationRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. جلب العمليات الناجحة (Transactions) عبر الـ Collection Group
  // 1. جلب العمليات الناجحة (Transactions) عبر الـ Collection Group مع الفلترة
  Future<RepoResult<UserTransactionModel>> getSuccessTransactionsPage({
    DocumentSnapshot? lastDocument,
    required int limit,
    String?
    subFilter, // إضافة المعامل هنا (مثلاً: 'autoConfirmedUniqueWithName' أو 'manualConfirmed')
  }) async {
    try {
      var query = _db
          .collectionGroup(TransactionFields.collectionName)
          .where(TransactionFields.status, isEqualTo: 'completed');

      // إضافة شرط الفلترة الفرعية إذا كان قادماً من الـ Controller
      if (subFilter != null && subFilter.isNotEmpty) {
        // افترضنا هنا أن اسم الحقل في الفايرستور هو confirmationType، قم بتغييره لاسم الحقل الفعلي لديك
        query = query.where(
          TransactionFields.transactionType,
          isEqualTo: subFilter,
        );
      }

      // الترتيب وتحديد الحد
      query = query
          .orderBy(TransactionFields.completedAt, descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snap = await query.get();

      final items = snap.docs.map((doc) {
        return UserTransactionModel.fromFirestore(doc.data(), doc.id);
      }).toList();

      return RepoResult(
        items: items,
        lastDoc: snap.docs.isNotEmpty ? snap.docs.last : lastDocument,
      );
    } catch (e) {
      print("error in repository : ${e.toString()}");
      return RepoResult(items: [], lastDoc: lastDocument);
    }
  }

  /*
  Future<RepoResult<UserTransactionModel>> getSuccessTransactionsPage({
    DocumentSnapshot? lastDocument,
    required int limit,
  }) async {
    var query = _db
        .collectionGroup(TransactionFields.collectionName)
        .where(TransactionFields.status, isEqualTo: 'completed')
        .orderBy(TransactionFields.completedAt, descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snap = await query.get();

    final items = snap.docs.map((doc) {
      return UserTransactionModel.fromFirestore(doc.data(), doc.id);
    }).toList();

    return RepoResult(
      items: items,
      lastDoc: snap.docs.isNotEmpty ? snap.docs.last : lastDocument,
    );
  }
*/
  // 2. جلب العمليات غير المطابقة (UnmatchedPayments)
  Future<RepoResult<UnmatchedPaymentModel>> getUnmatchedPage({
    DocumentSnapshot? lastDocument,
    required int limit,
  }) async {
    var query = _db
        .collection(UnmatchedFields.collectionName)
        .orderBy(UnmatchedFields.createdAt, descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snap = await query.get();

    final items = snap.docs.map((doc) {
      return UnmatchedPaymentModel.fromFirestore(doc.data(), doc.id);
    }).toList();

    return RepoResult(
      items: items,
      lastDoc: snap.docs.isNotEmpty ? snap.docs.last : lastDocument,
    );
  }

  // 3. جلب العمليات الفاشلة (FailedNotifications)
  Future<RepoResult<FailedNotificationModel>> getFailedPage({
    DocumentSnapshot? lastDocument,
    required int limit,
  }) async {
    var query = _db
        .collection(FailedFields.collectionName)
        .orderBy(FailedFields.receivedAt, descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snap = await query.get();

    final items = snap.docs.map((doc) {
      return FailedNotificationModel.fromFirestore(doc.data(), doc.id);
    }).toList();

    return RepoResult(
      items: items,
      lastDoc: snap.docs.isNotEmpty ? snap.docs.last : lastDocument,
    );
  }

  /// دالة لتأكيد الطلب يدوياً عبر الـ Transaction مباشرة من التطبيق
  /*
  Future<bool> verifyOrderDirectlyInFirestore({
    required String orderId,
    required String userId,
    required String matchReason,
    required String transactionType,
    required String text,
    required double amountFromBank,
    required String unmatchedDocId,
  }) async {
    try {
      // 1. تحديد مراجع المستندات (Document References)
      final DocumentReference orderRef = _db
          .collection(OrderModel.getOrderCollectionName)
          .doc(orderId); // تأكد من اسم الكولكشن الرئيسي عندك (مثلاً Orders)
      final DocumentReference userRef = _db.collection('User').doc(userId);
      final DocumentReference transactionRef = userRef
          .collection('Transactions')
          .doc(orderId);
      final DocumentReference unmatchedRef = _db
          .collection(UnmatchedFields.collectionName)
          .doc(unmatchedDocId);

      String? fcmToken;

      // 2. بدء المعاملة (Transaction)
      await _db.runTransaction((transaction) async {
        // جلب البيانات أولاً (شرط أساسي في الـ Transaction من جهة العميل)
        final DocumentSnapshot orderSnap = await transaction.get(orderRef);
        final DocumentSnapshot userSnap = await transaction.get(userRef);

        if (!orderSnap.exists) {
          throw Exception("الطلب غير موجود!");
        }

        // قراءة التوكن بأمان إذا كان موجوداً
        if (userSnap.exists && userSnap.data() != null) {
          final userData = userSnap.data() as Map<String, dynamic>;
          fcmToken = userData['fcmToken'];
        }

        // تحديث مستند الطلب الرئيسي
        transaction.update(orderRef, {
          OrderModel.getStatus: OrderStatus.pending.name,
          'Automated': true,
          'VerifiedAt': FieldValue.serverTimestamp(), // الوقت من السيرفر مباشرة
          'MatchReason': matchReason,
          'TransactionType': transactionType,
          'BankRawText': text,
        });

        // تحديث سجل المعاملات الفرعي (Sub-collection) داخل المستخدم
        // استخدام set مع merge: true يجعلها تعمل كـ update آمن حتى لو المستند غير موجود مسبقاً
        transaction.set(transactionRef, {
          'status': 'completed',
          'completedAt': FieldValue.serverTimestamp(),
          'transactionType': transactionType,
          'note': "تأكيد آلي ذكي",
        }, SetOptions(merge: true));

        transaction.delete(unmatchedRef);
      });

      // 3. إرسال إشعار الـ FCM (يتم بعد نجاح الترانزأكشن)
      // ملاحظة: إرسال FCM من التطبيق مباشرة يتطلب إعدادات خاصة، وغالباً يفضل بسيرفر،
      // لكن سأضع لك الطريقة المعتادة إذا كنت تستخدم دالة مستقلة أو تكتفي بالتحديث المحلي.
      // 2. إرسال الإشعار بعد نجاح الترانزأكشن بالكامل وبشكل منفصل
      if (fcmToken != null && fcmToken!.isNotEmpty) {
        // استدعاء دالة الـ Cloud Function الخاصة بك
        await _sendLocalOrFcmNotification(userId, orderId, amountFromBank);
      } else {
        print(
          "تنبيه: تم تحديث البيانات بنجاح، ولكن لم يتم إرسال إشعار لعدم وجود FCM Token للمستخدم.",
        );
      }

      return true; // نجحت العملية بالكامل
    } catch (e) {
      print("خطأ في تنفيذ الـ Transaction: $e");
      return false; // فشلت العملية بالكامل ولم تتأثر قاعدة البيانات
    }
  }
*/

  Future<bool> verifyOrderViaCloudFunction({
    required String orderId,
    required String userId,
    required String unmatchedDocId,
    required double amountFromBank,
    required String bankTextRow,
  }) async {
    try {
      // استدعاء الدالة السحابية باسمها الجديد
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable(
        'manualConfirmOrder',
      );

      // تمرير البيانات المطلوبة للدالة كـ Map
      final results = await callable.call(<String, dynamic>{
        'orderId': orderId,
        'userId': userId,
        'unmatchedDocId': unmatchedDocId,
        'amountFromBank': amountFromBank,
        'bankTextRow': bankTextRow,
      });

      // استقبال النتيجة من السيرفر
      if (results.data != null && results.data['success'] == true) {
        return true; // نجحت العملية بالكامل في السيرفر
      }

      return false;
    } catch (e) {
      print("❌ خطأ أثناء استدعاء Cloud Function: $e");
      return false;
    }
  }

  // دالة جانبية للتعامل مع الـ Token وإرسال الإشعار إن وجد
  Future<void> _sendLocalOrFcmNotification(
    String userId,
    String orderId,
    double amountFromBank,
  ) async {
    try {
      final userDoc = await _db.collection('User').doc(userId).get();
      final fcmToken = userDoc.data()?['fcmToken'];
      if (fcmToken != null) {
        // استدعاء نفس الـ Cloud Function التي لديك
        HttpsCallable callable = FirebaseFunctions.instance.httpsCallable(
          'sendSmartNotification',
        );

        // تمرير البيانات الخاصة بالطلب
        // ملاحظة: تأكد أن الـ Cloud Function في السيرفر مهيأة لاستقبال 'token'
        // أو قم بتحديثها لتدعم الإرسال عبر التوكن بجانب التوبيك.
        await callable.call(<String, dynamic>{
          'title': "تم تأكيد الدفع بنجاح ✅",
          'body': "استلمنا $amountFromBank شيكل لطلبك #$orderId",
          'topic': 'specific_store',
          'storeId': fcmToken,
        });
      }
    } catch (e) {
      throw ("خطأ في إرسال الإشعار: $e");
    }
  }
}














/*
class NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. جلب العمليات الناجحة (Collection Group) بنظام الصفحات
  Future<QuerySnapshot> getSuccessTransactionsPage({
    DocumentSnapshot? lastDocument,
    required int limit,
  }) async {
    var query = _firestore
        .collectionGroup('Transactions')
        .where('status', isEqualTo: 'completed')
        .orderBy('completedAt', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return await query.get();
  }

  // 2. جلب العمليات غير المطابقة بنظام الصفحات
  Future<QuerySnapshot> getUnmatchedPage({
    DocumentSnapshot? lastDocument,
    required int limit,
  }) async {
    var query = _firestore
        .collection('UnmatchedPayments')
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return await query.get();
  }

  // 3. جلب العمليات الفاشلة بنظام الصفحات
  Future<QuerySnapshot> getFailedPage({
    DocumentSnapshot? lastDocument,
    required int limit,
  }) async {
    var query = _firestore
        .collection('FailedNotifications')
        .orderBy('receivedAt', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return await query.get();
  }
}*/










/*
class NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<BankNotification>> getUnmatchedStream() {
    return _firestore
        .collection('UnmatchedPayments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BankNotification.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<BankNotification>> getFailedStream() {
    return _firestore
        .collection('FailedNotifications')
        .orderBy('receivedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BankNotification.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }
}
*/