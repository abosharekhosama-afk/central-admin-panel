import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

// كلاس مساعد لتجميع إحصائيات الطلبات
class OrderStats {
  final int totalOrders;
  final int completedOrders;
  final int rejectedOrders;
  final double totalRevenue;
  final double totalRejectedAmount;

  OrderStats({
    required this.totalOrders,
    required this.completedOrders,
    required this.rejectedOrders,
    required this.totalRevenue,
    required this.totalRejectedAmount,
  });
}

class DashboardController extends GetxController {
  static DashboardController get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. ستريم لعدد المستخدمين
  Stream<int> get usersCountStream => _db
      .collection('Users')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);

  // 2. ستريم لعدد التجار
  Stream<int> get storesCountStream => _db
      .collection('Stores')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);

  // 3. ستريم لعدد المناديب النشطين فقط
  Stream<int> get activeDriversCountStream => _db
      .collection('DeliveryDrivers')
      .where('isActive', isEqualTo: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.length);

  // 4. ستريم لإحصائيات الطلبات (زمنية: مثلاً لهذا الشهر)
  Stream<OrderStats> get currentMonthOrderStatsStream {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);

    return _db
        .collection('Orders')
        .where('orderDate', isGreaterThanOrEqualTo: firstDayOfMonth)
        .snapshots()
        .map((snapshot) {
          int completed = 0;
          int rejected = 0;
          double revenue = 0.0;
          double rejectedAmount = 0.0;

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final status = data['status'] ?? '';
            final total = (data['totalAmount'] ?? 0.0).toDouble();
            final rejAmount = (data['rejectedAmount'] ?? 0.0).toDouble();

            if (status == 'Completed' || status == 'Delivered') {
              completed++;
              revenue += total;
            } else if (status == 'Rejected' || status == 'Cancelled') {
              rejected++;
              rejectedAmount += rejAmount;
            }
          }

          return OrderStats(
            totalOrders: snapshot.docs.length,
            completedOrders: completed,
            rejectedOrders: rejected,
            totalRevenue: revenue,
            totalRejectedAmount: rejectedAmount,
          );
        });
  }
}
