import 'package:admin_store_app/features/AdminRequests/controller/CancellationController.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class AdminProcessCancellationScreen extends StatefulWidget {
  final String reviewRequestId;
  final String storeOrderId;
  final String productId;
  final String productName;
  final double totalAmount;
  final String requestType;

  const AdminProcessCancellationScreen({
    Key? key,
    required this.reviewRequestId,
    required this.storeOrderId,
    required this.productId,
    required this.productName,
    required this.totalAmount,
    required this.requestType,
  }) : super(key: key);

  @override
  State<AdminProcessCancellationScreen> createState() =>
      _AdminProcessCancellationScreenState();
}

class _AdminProcessCancellationScreenState
    extends State<AdminProcessCancellationScreen> {
  final TextEditingController _notesController = TextEditingController();
  final CancellationController controller = Get.find<CancellationController>();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCancelRequest = widget.requestType == 'cancel_prepared_item';

    // 🟢 فحص حالة الثيم الحالي للجهاز (داكن أم فاتح) لضبط ألوان عناصر الشاشة بالكامل
    final bool dark = THelperFunctions.isDarkMode(context);

    // إعدادات الألوان المتناسقة مع نوع المستند
    final Color accentColor = isCancelRequest
        ? const Color(0xFFEF4444)
        : const Color(0xFFF59E0B);

    return Scaffold(
      // خلفيات ديناميكية متكيفة (Slate للمظلم و Pure Slate/Grey خفيف للمضيء)
      backgroundColor: dark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'مراجعة مستند معلق',
          style: TextStyle(
            color: dark ? Colors.white : const Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: dark ? Colors.white : const Color(0xFF0F172A),
            size: 18,
          ),
          onPressed: () => Get.back(),
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor:
              Colors.transparent, // جعل شريط الحالة شفافاً ليأخذ لون الـ AppBar
          statusBarIconBrightness: dark
              ? Brightness.light
              : Brightness.dark, // أيقونات بيضاء في الداكن وسوداء في الفاتح
          statusBarBrightness: dark
              ? Brightness.dark
              : Brightness.light, // للـ iOS
        ),
      ),
      body: Stack(
        children: [
          /// توهج نيون خلفي ديناميكي متكيف مع الإضاءة والظلام
          Positioned(
            top: -40,
            left: -40,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(dark ? 0.12 : 0.08),
                    blurRadius: 140,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),

          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// بطاقة السند الرئيسي الزجاجية المتكيفة (Premium Glassmorphic)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    // 🟢 تتغير الخلفية هنا لتصبح بيضاء ناصعة في الثيم المضيء مع شفافية أنيقة
                    color: dark
                        ? const Color(0xFF1E293B).withOpacity(0.85)
                        : Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: dark
                          ? const Color(0xFF334155).withOpacity(0.5)
                          : Colors.grey.withOpacity(0.15),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: dark
                            ? Colors.black.withOpacity(0.25)
                            : Colors.grey.withOpacity(0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // شارة نوع الطلب العلوي
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isCancelRequest
                              ? 'طلب إلغاء منتج قيد التحضير 🛑'
                              : 'طلب إرجاع منتج مشحون 🔄',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // اسم المنتج الرئيسي
                      Text(
                        widget.productName,
                        style: TextStyle(
                          color: dark ? Colors.white : const Color(0xFF0F172A),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Divider(
                        color: dark
                            ? const Color(0xFF334155)
                            : Colors.grey.withOpacity(0.15),
                      ),
                      const SizedBox(height: 10),

                      // تفاصيل السند الورقية عبر أسطر مرنة واضحة
                      _buildDetailRow(
                        'معرف المراجعة الفريد',
                        widget.reviewRequestId,
                        dark,
                      ),
                      _buildDetailRow(
                        'معرف طلب المتجر الأصل',
                        widget.storeOrderId,
                        dark,
                      ),
                      _buildDetailRow(
                        'رقم المنتج المستهدف',
                        widget.productId,
                        dark,
                      ),

                      const SizedBox(height: 10),
                      Divider(
                        color: dark
                            ? const Color(0xFF334155)
                            : Colors.grey.withOpacity(0.15),
                      ),
                      const SizedBox(height: 14),

                      // المجموع المالي الكلي المسترد للعميل
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'المجموع المسترد للعميل:',
                            style: TextStyle(
                              color: dark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${widget.totalAmount} ₪',
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                /// حقل إدخال الملاحظات الإدارية المطور بـ Neumorphic Elements
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    'ملاحظات المراجعة الفنية والإدارية',
                    style: TextStyle(
                      color: dark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF475569),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'اكتب تبرير القرار الإداري هنا ليتم حفظه بالسجل المحاسبي العام...',
                    hintStyle: TextStyle(
                      color: dark
                          ? const Color(0xFF64748B)
                          : const Color(0xFF94A3B8),
                      fontSize: 12.5,
                    ),
                    // 🟢 تعديل لون تعبئة الحقل تزامناً مع درجات الإضاءة المحيطة
                    fillColor: dark ? const Color(0xFF1E293B) : Colors.white,
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: dark
                            ? const Color(0xFF334155)
                            : Colors.grey.withOpacity(0.2),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Color(0xFF6366F1),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 36),

                /// أزرار اتخاذ القرار المدعومة بالبنية التفاعلية للحالة الإدارية
                Obx(() {
                  if (controller.isActionLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6366F1),
                      ),
                    );
                  }

                  return Row(
                    children: [
                      // زر الرفض
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _handleDecision('reject'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(
                              color: Color(0xFFEF4444),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'رفض الطلب بالكامل',
                            style: TextStyle(
                              color: Color(0xFFEF4444),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // زر الموافقة والصرف المالي
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _handleDecision('approve'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: const Color(0xFF10B981),
                            elevation: dark ? 2 : 4,
                            shadowColor: const Color(
                              0xFF10B981,
                            ).withOpacity(dark ? 0.15 : 0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'موافقة ورد الأموال 💰',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// دالة بناء صفوف تفاصيل المستند بتناسق لوني تام
  Widget _buildDetailRow(String label, String value, bool dark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: dark ? const Color(0xFF64748B) : const Color(0xFF64748B),
              fontSize: 12.5,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: dark ? Colors.white : const Color(0xFF1E293B),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              fontFamily:
                  'Courier', // الحفاظ على مظهر مميز ومحايد للمعرفات الرقمية والرموز
            ),
          ),
        ],
      ),
    );
  }

  void _handleDecision(String action) async {
    final bool success = await controller.submitAdminAction(
      storeOrderId: widget.storeOrderId,
      productId: widget.productId,
      action: action,
      adminNotes: _notesController.text.trim(),
    );

    if (success) {
      Get.back();
    }
  }
}






/*
class AdminProcessCancellationScreen extends StatefulWidget {
  final String reviewRequestId;
  final String storeOrderId;
  final String productId;
  final String productName;
  final double totalAmount;
  final String requestType;

  const AdminProcessCancellationScreen({
    Key? key,
    required this.reviewRequestId,
    required this.storeOrderId,
    required this.productId,
    required this.productName,
    required this.totalAmount,
    required this.requestType,
  }) : super(key: key);

  @override
  State<AdminProcessCancellationScreen> createState() =>
      _AdminProcessCancellationScreenState();
}

class _AdminProcessCancellationScreenState
    extends State<AdminProcessCancellationScreen> {
  final TextEditingController _notesController = TextEditingController();
  final CancellationController controller = Get.find<CancellationController>();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCancelRequest = widget.requestType == 'cancel_prepared_item';

    return Scaffold(
      backgroundColor: TColors.lightBackground,
      appBar: AppBar(
        backgroundColor: TColors.lightBackground,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'مراجعة مستند معلق',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          // توهج نيون خلفي للتصميم العالمي الفاخر
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // نترك اللون الأساسي شفافاً أو خفيفاً جداً
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: isCancelRequest
                        ? Colors.redAccent.withOpacity(
                            0.15,
                          ) // زدنا الشفافية قليلاً لتعويض التمويه
                        : Colors.amberAccent.withOpacity(0.15),
                    blurRadius:
                        120, // هنا نضع قيمة التمويه العالية لتوزيع الضوء بشكل ناعم
                    spreadRadius:
                        40, // لزيادة مدى انتشار التوهج النيوني خلف البطاقة
                  ),
                ],
              ),
            ),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // بطاقة السند الرئيسي الزجاجية
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF334155).withOpacity(0.6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCancelRequest
                            ? 'طلب إلغاء منتج قيد التحضير 🛑'
                            : 'طلب إرجاع منتج مشحون 🔄',
                        style: TextStyle(
                          color: isCancelRequest
                              ? Colors.redAccent
                              : Colors.amberAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.productName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(color: Color(0xFF334155)),
                      const SizedBox(height: 14),

                      _buildDetailRow(
                        'معرف المراجعة الفريد:',
                        widget.reviewRequestId,
                      ),
                      _buildDetailRow(
                        'معرف طلب المتجر الأصل:',
                        widget.storeOrderId,
                      ),
                      _buildDetailRow('رقم المنتج المستهدف:', widget.productId),

                      const SizedBox(height: 14),
                      const Divider(color: Color(0xFF334155)),
                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'المجموع المسترد للعميل:',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${widget.totalAmount} ₪',
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // حقل ادخال الملاحظات
                const Text(
                  ' ملاحظات المراجعة الفنية والإدارية',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                    hintText:
                        'اكتب تبرير القرار الإداري هنا ليتم حفظه بالسجل المحاسبي العام...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                    fillColor: const Color(0xFF1E293B),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF334155)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFF6366F1),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // أزرار المعالجة المدعومة بـ Obx لمراقبة التحميل
                Obx(() {
                  if (controller.isActionLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6366F1),
                      ),
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _handleDecision('reject'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            side: const BorderSide(
                              color: Color(0xFFEF4444),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'رفض الطلب بالكامل',
                            style: TextStyle(
                              color: Color(0xFFEF4444),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _handleDecision('approve'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            backgroundColor: const Color(0xFF10B981),
                            elevation: 4,
                            shadowColor: const Color(
                              0xFF10B981,
                            ).withOpacity(0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'موافقة ورد الأموال 💰',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _handleDecision(String action) async {
    final bool success = await controller.submitAdminAction(
      storeOrderId: widget.storeOrderId,
      productId: widget.productId,
      action: action,
      adminNotes: _notesController.text.trim(),
    );

    if (success) {
      Get.back(); // العودة للوحة الفلاتر فور اتمام العملية بنجاح لتجديد القائمة تلقائياً
    }
  }
}
*/