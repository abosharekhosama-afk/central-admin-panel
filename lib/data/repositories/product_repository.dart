import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class ProductRepository extends GetxController {
  final _db = FirebaseFirestore.instance;

  Future<List<ProductModel>> getProductsByStore(String storeId) async {
    try {
      final snapshot = await _db
          .collection("Products")
          .where("StorId", isEqualTo: storeId)
          .get();
      return snapshot.docs.map((e) => ProductModel.fromSnapshot(e)).toList();
    } on FirebaseException catch (e) {
      throw e.message ?? "خطأ في الاتصال بقاعدة البيانات";
    } catch (e) {
      throw "حدث خطأ غير متوقع";
    }
  }
}
