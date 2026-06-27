import 'package:admin_store_app/features/addresses/model/address_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class AddressRepository extends GetxController {
  static AddressRepository get instance => Get.find();

  final _db = FirebaseFirestore.instance;

  // جلب جميع العناوين
  Future<List<AddressModel>> getAllAddresses() async {
    try {
      final result = await _db
          .collection('Addresses')
          .orderBy('DateTime', descending: true)
          .get();
      return result.docs.map((doc) => AddressModel.fromSnapshot(doc)).toList();
    } on FirebaseException catch (e) {
      throw 'خطأ في Firebase: ${e.message}';
    } catch (e) {
      throw 'حدث خطأ غير متوقع، حاول مرة أخرى';
    }
  }

  // إضافة أو تحديث عنوان
  Future<void> saveAddress(AddressModel address, String id) async {
    try {
      await _db.collection('Addresses').doc(id).set(address.toJson());
    } on FirebaseException catch (e) {
      throw e.message ?? 'فشل حفظ العنوان';
    }
  }

  // حذف عنوان
  Future<void> deleteAddress(String id) async {
    try {
      await _db.collection('Addresses').doc(id).delete();
    } catch (e) {
      throw 'فشل حذف العنوان';
    }
  }
}
