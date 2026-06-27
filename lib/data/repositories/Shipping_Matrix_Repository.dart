import 'package:admin_store_app/features/addresses/model/Shipping_Rate_Matrix_Model.dart';
import 'package:admin_store_app/features/addresses/model/shipping_rate_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ShippingMatrixRepository extends GetxController {
  static ShippingMatrixRepository get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // جلب العناوين المخزنة لتغذية القوائم المنسدلة (Dropdowns)
  Future<List<ShippingRateModel>> fetchExistingAddresses() async {
    try {
      final snapshot = await _db
          .collection('ShippingRates')
          .get(); // كوليكشن العناوين الحالي لديك
      return snapshot.docs
          .map((doc) => ShippingRateModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب قائمة العناوين المتاحة: $e';
    }
  }

  // حفظ أو تحديث تسعيرة مصفوفة الشحن
  Future<void> saveShippingRate(ShippingRateMatrixModel matrix) async {
    try {
      await _db
          .collection("ShippingRatesMatrix")
          .doc(matrix.id)
          .set(matrix.toJson());
    } catch (e) {
      throw 'خطأ أثناء حفظ تكلفة الشحن: $e';
    }
  }

  // حذف تسعيرة شحن
  Future<void> deleteShippingRate(String id) async {
    try {
      await _db.collection("ShippingRatesMatrix").doc(id).delete();
    } catch (e) {
      throw 'خطأ أثناء حذف تكلفة الشحن: $e';
    }
  }

  // جلب البيانات مع الـ Pagination والبحث
  Future<QuerySnapshot<Map<String, dynamic>>> getShippingRates({
    DocumentSnapshot? lastDoc,
    int limit = 10,
    String searchQuery = '',
  }) async {
    try {
      Query<Map<String, dynamic>> query = _db
          .collection("ShippingRatesMatrix")
          .orderBy('updatedAt', descending: true);

      // الفلترة بالبحث إذا وُجد (يبحث في حقل fromCity)
      if (searchQuery.isNotEmpty) {
        query = _db
            .collection("ShippingRatesMatrix")
            .where('fromCity', isEqualTo: searchQuery)
            .orderBy('updatedAt', descending: true);
      }

      if (lastDoc != null && searchQuery.isEmpty) {
        query = query.startAfterDocument(lastDoc);
      }

      return await query.limit(limit).get();
    } catch (e) {
      throw 'خطأ أثناء جلب مصفوفة الشحن: $e';
    }
  }
}
