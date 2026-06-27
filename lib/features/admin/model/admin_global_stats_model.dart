class AdminGlobalStats {
  final int totalOrders;
  final double totalPotentialRevenue;
  final int acceptedOrders;
  final int rejectedOrders;
  final int completedOrders;
  final Map<String, double> monthlySales; // لتخزين مبيعات كل شهر ديناميكياً

  AdminGlobalStats({
    this.totalOrders = 0,
    this.totalPotentialRevenue = 0.0,
    this.acceptedOrders = 0,
    this.rejectedOrders = 0,
    this.completedOrders = 0,
    this.monthlySales = const {},
  });

  // ✅ التحويل من Firestore Snapshot
  factory AdminGlobalStats.fromSnapshot(Map<String, dynamic> data) {
    // معالجة مبيعات الأشهر (تحويل القيم داخل الـ Map إلى double)
    Map<String, double> processedMonthlySales = {};
    if (data[GlobalStatsFields.monthlySales] != null) {
      (data[GlobalStatsFields.monthlySales] as Map<String, dynamic>).forEach((
        key,
        value,
      ) {
        processedMonthlySales[key] = (value is num) ? value.toDouble() : 0.0;
      });
    }

    return AdminGlobalStats(
      totalOrders: data[GlobalStatsFields.totalOrders] ?? 0,
      totalPotentialRevenue:
          (data[GlobalStatsFields.totalPotentialRevenue] is num)
          ? data[GlobalStatsFields.totalPotentialRevenue].toDouble()
          : 0.0,
      acceptedOrders: data[GlobalStatsFields.acceptedOrders] ?? 0,
      rejectedOrders: data[GlobalStatsFields.rejectedOrders] ?? 0,
      completedOrders: data[GlobalStatsFields.completedOrders] ?? 0,
      monthlySales: processedMonthlySales,
    );
  }

  // ✅ التحويل إلى Map للإرسال أو التحديث (إذا احتجت تحديث يدوي)
  Map<String, dynamic> toMap() {
    return {
      GlobalStatsFields.totalOrders: totalOrders,
      GlobalStatsFields.totalPotentialRevenue: totalPotentialRevenue,
      GlobalStatsFields.acceptedOrders: acceptedOrders,
      GlobalStatsFields.rejectedOrders: rejectedOrders,
      GlobalStatsFields.completedOrders: completedOrders,
      GlobalStatsFields.monthlySales: monthlySales,
    };
  }

  // ✅ وظيفة مساعدة لجلب مبيعات شهر محدد بسهولة
  double getSalesByMonth(int year, int month) {
    String key = "$year-$month";
    return monthlySales[key] ?? 0.0;
  }
}

class GlobalStatsFields {
  static const String totalOrders = "totalOrders";
  static const String totalPotentialRevenue = "totalPotentialRevenue";
  static const String acceptedOrders = "acceptedOrders";
  static const String rejectedOrders = "rejectedOrders";
  static const String completedOrders = "completedOrders";
  static const String monthlySales = "monthlySales"; // الخريطة (Map)
}





/*
exports.sendSmartNotification = functions.https.onCall(async (data, context) => {
    // التحقق من هوية المرسل (الأمان)
  /*  if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'Permission denied.');
    }*/

    const { title, body, topic, storeId } = data;

    const message = {
        notification: { title, body },
        // إضافة بيانات إضافية للتحكم في فتح الصفحات داخل التطبيق
        data: {
            click_action: "FLUTTER_NOTIFICATION_CLICK",
            id: storeId || "",
            type: "promotion"
        },
        topic: topic,
    };

    try {
        await admin.messaging().send(message);
        return { success: true, message: "Notification sent successfully" };
    } catch (error) {
        throw new functions.https.HttpsError('internal', error.message);
    }
});*/