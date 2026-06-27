import 'package:admin_store_app/features/stores/models/user_stor_model.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class StoreRepository extends GetxController {
  static StoreRepository get instance => Get.find();
  final _db = FirebaseFirestore.instance;

  // جلب كافة المتاجر
  Future<List<StoreModel>> getAllStores() async {
    try {
      final snapshot = await _db
          .collection(StoreModel.getStoreCollectionName)
          .get();
      return snapshot.docs.map((doc) => StoreModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'خطأ أثناء جلب المتاجر: $e';
    }
  }

  // تحديث حالة المتجر (قبول/رفض/تعليق)
  Future<void> updateStoreStatus(String storeId, String status) async {
    try {
      final batch = _db.batch();

      // 1. مرجع مستند المتجر المراد تحديث حالته
      final storeRef = _db
          .collection(StoreModel.getStoreCollectionName)
          .doc(storeId);

      batch.update(storeRef, {
        StoreModel.getStoreStatus: status,
        StoreModel.getUpdatedAt: FieldValue.serverTimestamp(),
      });

      // 2. مرجع مستند المتاجر المعطلة في إعدادات النظام
      final systemSettingsRef = _db
          .collection('SystemSettings')
          .doc('disabled_stores');

      // فحص الحالة: إذا كانت الحالة محظور (banned) أو متوقف (blocked/inactive)
      // 💡 ملاحظة: قم بتغيير النصوص أدناه لتطابق مسميات الـ Enum (StoreStatus) لديك بدقة
      if (status == StoreStatus.pending.name ||
          status == StoreStatus.suspended.name) {
        // إضافة معرف المتجر إلى مصفوفة المعطلين
        batch.update(systemSettingsRef, {
          'ids': FieldValue.arrayUnion([storeId]),
        });
      } else {
        // إذا عادت حالة المتجر إلى مفعّل (active) أو مقبول (approved)، نقوم بإزالته من المصفوفة
        batch.update(systemSettingsRef, {
          'ids': FieldValue.arrayRemove([storeId]),
        });
      }
      // تنفيذ العمليتين معاً في طلب شبكة واحد سريع
      await batch.commit();
    } catch (e) {
      throw 'فشل تحديث حالة المتجر: $e';
    }
  }

  Future<void> updateVerificationStatus(String storeId, bool isVerified) async {
    try {
      await _db
          .collection(StoreModel.getStoreCollectionName)
          .doc(storeId)
          .update({
            StoreModel.getIsVerified: isVerified,
            StoreModel.getUpdatedAt: FieldValue.serverTimestamp(),
          });
    } catch (e) {
      throw 'فشل تحديث حالة التوثيق: $e';
    }
  }

  Future<void> updateCommissionRate(
    String storeId,
    double commissionRate,
  ) async {
    try {
      await _db
          .collection(StoreModel.getStoreCollectionName)
          .doc(storeId)
          .update({
            StoreModel.getCommissionRate: commissionRate,
            StoreModel.getUpdatedAt: FieldValue.serverTimestamp(),
          });
    } catch (e) {
      throw 'فشل تحديث نسبة العمولة: $e';
    }
  }

  Future<StoreModel> getStoreById(String storeId) async {
    try {
      final snapshot = await _db
          .collection(StoreModel.getStoreCollectionName)
          .doc(storeId)
          .get();
      if (snapshot.exists) {
        return StoreModel.fromSnapshot(snapshot);
      }
      return StoreModel.empty();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب البيانات: $e';
    }
  }

  /*Future<StoreModel> getUserById(String userId) async {
    try {
      final snapshot = await _db
          .collection(StoreModel.getStoreCollectionName)
          .doc(stouserIdreId)
          .get();
      if (snapshot.exists) {
        return StoreModel.fromSnapshot(snapshot);
      }
      return StoreModel.empty();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب البيانات: $e';
    }
  }
*/
}
