import 'package:admin_store_app/features/addresses/model/shipping_rate_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ShippingRepository extends GetxController {
  static ShippingRepository get instance => Get.find();
  final _db = FirebaseFirestore.instance;

  // جلب كافة البيانات وتحويلها مباشرة إلى قائمة من الموديلات
  Future<List<ShippingRateModel>> fetchAllShippingData() async {
    try {
      final snapshot = await _db.collection('ShippingRates').get();
      return snapshot.docs
          .map((doc) => ShippingRateModel.fromSnapshot(doc))
          .toList();
    } on FirebaseException catch (e) {
      throw 'حدث خطأ في قاعدة البيانات: ${e.message}';
    } catch (e) {
      throw 'عذراً، حدث خطأ غير متوقع أثناء جلب البيانات.';
    }
  }

  // إضافة أو تحديث مستند باستخدام الـ Model
  Future<void> upsertShippingRate(ShippingRateModel shippingRate) async {
    try {
      await _db
          .collection('ShippingRates')
          .doc(shippingRate.id)
          .set(shippingRate.toJson());
    } on FirebaseException catch (e) {
      throw e.message ?? 'فشل حفظ البيانات';
    }
  }

  // تحديث حقول معينة لمستند
  Future<void> updateShippingRate(String id, Map<String, dynamic> data) async {
    try {
      await _db.collection('ShippingRates').doc(id).update(data);
    } on FirebaseException catch (e) {
      throw 'خطأ في قاعدة البيانات: ${e.message}';
    } catch (e) {
      throw 'حدث خطأ غير متوقع، يرجى المحاولة لاحقاً';
    }
  }

  // حذف مستند
  Future<void> deleteShippingRate(String id) async {
    try {
      await _db.collection('ShippingRates').doc(id).delete();
    } catch (e) {
      throw 'فشل حذف البيانات';
    }
  }
}




/*
class ShippingRepository extends GetxController {
  static ShippingRepository get instance => Get.find();
  final _db = FirebaseFirestore.instance;

  // جلب كافة البيانات من Firebase
  Future<List<Map<String, dynamic>>> fetchAllShippingData() async {
    try {
      final snapshot = await _db.collection('ShippingRates').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } on FirebaseException catch (e) {
      throw 'حدث خطأ في قاعدة البيانات: ${e.message}';
    } catch (e) {
      throw 'عذراً، حدث خطأ غير متوقع أثناء جلب البيانات.';
    }
  }

  // إضافة أو تحديث شارع معين
  Future<void> upsertShippingRate(Map<String, dynamic> data) async {
    try {
      // نستخدم معرف فريد يجمع (المحافظة_الحي_الشارع) لضمان عدم التكرار
      String id = "${data['governorate']}_${data['city']}_${data['street']}";
      await _db.collection('ShippingRates').doc(id).set(data);
    } on FirebaseException catch (e) {
      throw e.message ?? 'فشل حفظ البيانات';
    }
  }

  // حذف شارع
  Future<void> deleteShippingRate(String id) async {
    try {
      await _db.collection('ShippingRates').doc(id).delete();
    } catch (e) {
      throw 'فشل حذف البيانات';
    }
  }

  Future<void> updateShippingRate(String id, Map<String, dynamic> data) async {
    try {
      await _db.collection('ShippingRates').doc(id).update(data);
    } on FirebaseException catch (e) {
      throw 'خطأ في قاعدة البيانات: ${e.message}';
    } catch (e) {
      throw 'حدث خطأ غير متوقع، يرجى المحاولة لاحقاً';
    }
  }
}
*/