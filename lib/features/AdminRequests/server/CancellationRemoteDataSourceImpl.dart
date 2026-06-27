import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

abstract class CancellationRemoteDataSource {
  Future<List<Map<String, dynamic>>> getAdminReviewRequests();
  Future<Map<String, dynamic>> processItemCancellation({
    required String storeOrderId,
    required String productId,
    required String action,
    required String adminNotes,
  });
}

class CancellationRemoteDataSourceImpl implements CancellationRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  CancellationRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _functions = functions ?? FirebaseFunctions.instance;

  @override
  Future<List<Map<String, dynamic>>> getAdminReviewRequests() async {
    try {
      // جلب الطلبات التي تنتظر موافقة الأدمن فقط وترتيبها من الأحدث للأقدم
      final snapshot = await _firestore
          .collection('AdminReviewRequests')
          .where('status', isEqualTo: 'pending_admin_approval')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw Exception('حدث خطأ أثناء جلب طلبات المراجعة من السيرفر: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> processItemCancellation({
    required String storeOrderId,
    required String productId,
    required String action,
    required String adminNotes,
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable(
        'processAdminItemCancellation',
      );

      final response = await callable.call(<String, dynamic>{
        'storeOrderId': storeOrderId,
        'productId': productId,
        'action': action,
        'adminNotes': adminNotes,
      });

      return Map<String, dynamic>.from(response.data as Map);
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'خطأ في معالجة طلب السيرفر السحابي');
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع أثناء الاتصال بالخادم');
    }
  }
}
