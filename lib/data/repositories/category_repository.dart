import 'package:admin_store_app/features/categories/models/category_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class CategoryRepository extends GetxController {
  static CategoryRepository get instance => Get.find();
  final _db = FirebaseFirestore.instance;

  // جلب كل التصنيفات
  Future<List<CategoryModel>> getAllCategories() async {
    final snapshot = await _db.collection("Categories").get();
    return snapshot.docs.map((doc) => CategoryModel.fromSnapshot(doc)).toList();
  }

  // إضافة تصنيف جديد
  Future<void> addCategory(CategoryModel category) async {
    await _db.collection("Categories").add(category.toJson());
  }

  // تحديث تصنيف موجود
  Future<void> updateCategory(CategoryModel category) async {
    await _db
        .collection("Categories")
        .doc(category.id)
        .update(category.toJson());
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _db.collection("Categories").doc(categoryId).delete();
    } catch (e) {
      throw "حدث خطأ أثناء محاولة حذف التصنيف";
    }
  }
}
