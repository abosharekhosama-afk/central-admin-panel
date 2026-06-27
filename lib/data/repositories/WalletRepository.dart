import 'package:admin_store_app/features/users/models/TransactionModel.dart';
import 'package:admin_store_app/features/users/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class WalletRepository extends GetxController {
  static WalletRepository get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // جلب أول 20 عملية أو جلب المزيد بناءً على آخر مستند
  Future<QuerySnapshot<Map<String, dynamic>>> getTransactionsPaged({
    required String userId,
    required int limit,
    DocumentSnapshot? lastDocument,
    TransactionType? typeFilter,
  }) async {
    Query query = _db
        .collection(UserModel.getUserCollectionName)
        .doc(userId)
        .collection(TransactionModel.getTransactionsCollectionName)
        .orderBy(TransactionModel.getDate, descending: true)
        .limit(limit);

    // إذا كان هناك فلتر لنوع العملية (مشتريات أو مستردات)
    // 2. 🌟 معالجة الفلتر الذكي للمرتجعات (سواء كانت refund أو partial_refund)
    if (typeFilter != null) {
      if (typeFilter == TransactionType.refund) {
        // الفايرستور سيجلب أي مستند يحتوي على "refund" أو "partial_refund" في حقل الـ type
        query = query.where('type', whereIn: ['refund', 'partial_refund']);
      } else {
        query = query.where('type', isEqualTo: typeFilter.name);
      }
    }

    // إذا كنا نريد جلب الصفحة التالية
    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return await query.get() as QuerySnapshot<Map<String, dynamic>>;
  }

  // يبقى الرصيد كـ Stream لأنه يتغير نادراً ويجب أن يكون فورياً
  Stream<double> getWalletBalance(String userId) {
    return _db
        .collection(UserModel.getUserCollectionName)
        .doc(userId)
        .snapshots()
        .map((doc) => (doc.data()?['walletBalance'] ?? 0.0).toDouble());
  }
}

/*
class WalletRepository extends GetxController {
  static WalletRepository get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // جلب أول 20 عملية أو جلب المزيد بناءً على آخر مستند
  Future<QuerySnapshot<Map<String, dynamic>>> getTransactionsPaged({
    required String userId,
    required int limit,
    DocumentSnapshot? lastDocument,
    TransactionType? typeFilter,
  }) async {
    Query query = _db
        .collection(UserModel.getUserCollectionName)
        .doc(userId)
        .collection(TransactionModel.getTransactionsCollectionName)
        .orderBy(TransactionModel.getDate, descending: true)
        .limit(limit);

    // إذا كان هناك فلتر لنوع العملية (مشتريات أو مستردات)
    if (typeFilter != null) {
      query = query.where('type', isEqualTo: typeFilter.name);
    }

    // إذا كنا نريد جلب الصفحة التالية
    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return await query.get() as QuerySnapshot<Map<String, dynamic>>;
  }

  // يبقى الرصيد كـ Stream لأنه يتغير نادراً ويجب أن يكون فورياً
  Stream<double> getWalletBalance(String userId) {
    return _db
        .collection(UserModel.getUserCollectionName)
        .doc(userId)
        .snapshots()
        .map((doc) => (doc.data()?['walletBalance'] ?? 0.0).toDouble());
  }
}*/
