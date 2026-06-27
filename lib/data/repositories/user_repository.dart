import 'package:admin_store_app/features/users/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class UserRepository extends GetxController {
  static UserRepository get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// جلب أول 15 مستخدم
  // داخل UserRepository
  Future<UserPaginationResult> fetchUsers({
    int limit = 15,
    DocumentSnapshot? lastDoc,
  }) async {
    try {
      // 1. بناء الاستعلام مع تحديد النوع لضمان التوافق
      Query<Map<String, dynamic>> query = _db
          .collection(UserModel.getUserCollectionName)
          .limit(limit);

      // إذا كان هناك مستند سابق، ابدأ من بعده
      if (lastDoc != null) {
        query = query.startAfterDocument(lastDoc);
      }

      final snapshot = await query.get();
      final users = snapshot.docs.map((doc) {
        // نقوم بتحويل النوع هنا باستخدام as
        //final typedDoc = doc as DocumentSnapshot<Map<String, dynamic>>;
        return UserModel.fromSnapshot(doc);
      }).toList();

      // الحصول على آخر مستند من الـ snapshot الحالي مباشرة (بدون قراءة إضافية)
      final lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return UserPaginationResult(users, lastDocument);
    } catch (e) {
      throw 'حدث خطأ: $e';
    }
  }

  /// جلب المستخدمين التاليين (Pagination)
  Future<List<UserModel>> fetchMoreUsers(
    DocumentSnapshot lastDoc, {
    int limit = 10,
  }) async {
    try {
      final snapshot = await _db
          .collection(UserModel.getUserCollectionName)
          .startAfterDocument(lastDoc)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المزيد من البيانات: $e';
    }
  }

  /// البحث عن مستخدم بالاسم أو الرقم التعريف
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      // ملاحظة: البحث في Firestore محدود، يفضل استخدام خوارزمية البحث النصي أو البحث المتطابق
      final snapshot = await _db
          .collection(UserModel.getUserCollectionName)
          .where(UserModel.getUsername, isGreaterThanOrEqualTo: query)
          .where(UserModel.getUsername, isLessThanOrEqualTo: '$query\uf8ff')
          .get();
      return snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'خطأ في البحث: $e';
    }
  }
}

// ننشئ كلاس بسيط لتغليف النتيجة (أو استخدم Map)
class UserPaginationResult {
  final List<UserModel> users;
  final DocumentSnapshot? lastDoc;
  UserPaginationResult(this.users, this.lastDoc);
}
