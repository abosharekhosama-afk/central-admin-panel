import 'package:admin_store_app/core/common/widgets/chips/TModernScrollableFilter.dart';
import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/features/merchants/controllers/AdminPaymentController.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminPaymentReviewScreen extends StatelessWidget {
  const AdminPaymentReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // جلب نسخة الـ Controller المحدثة
    final controller = Get.put(AdminPaymentController());
    final bool dark = THelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "مراجعة الحوالات البنكية",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: Column(
        children: [
          /// شريط الفلترة العالمي المشترك ممرر له حالات الفلترة
          Obx(
            () => TModernScrollableFilter<String>(
              options: const ["pending", "approved", "rejected", "all"],
              selectedOption: controller.activeFilter.value,
              labelBuilder: (filter) {
                if (filter == "pending") return "قيد الانتظار";
                if (filter == "approved") return "المقبولة";
                if (filter == "rejected") return "المرفوضة";
                return "الكل";
              },
              iconBuilder: (filter) {
                if (filter == "pending") return Icons.hourglass_empty_rounded;
                if (filter == "approved")
                  return Icons.check_circle_outline_rounded;
                if (filter == "rejected") return Icons.cancel_outlined;
                return Icons.list_alt_rounded;
              },
              onOptionSelected: (filter) {
                controller.changeFilter(filter);
              },
            ),
          ),

          const SizedBox(height: TSizes.spaceBtwItems),

          /// قائمة عرض الطلبات تدعم الـ Pagination والسحب للتحديث
          Expanded(
            child: Obx(() {
              // حالة التحميل الأساسية لأول دفعة بيانات
              if (controller.isLoading.value &&
                  controller.paymentRequests.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final requests = controller.filteredRequests;
              if (requests.isEmpty) {
                return const Center(
                  child: Text("لا توجد طلبات مراجعة في هذا القسم"),
                );
              }

              return RefreshIndicator(
                color: TColors.primary,
                onRefresh: () => controller
                    .refreshData(), // ميزة السحب لأسفل لتحديث البيانات يدوياً
                child: ListView.builder(
                  // 🟢 ربط مستشعر التمرير هنا لالتقاط حركات النزول وتفعيل جلب الـ 10 التالية
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: TSizes.defaultSpace,
                    vertical: TSizes.spaceBtwItems,
                  ),
                  // زيادة الطول بمقدار 1 لعرض الـ Loader في الأسفل عند جلب المزيد
                  itemCount: requests.length + 1,
                  itemBuilder: (context, index) {
                    // إذا وصلنا للعنصر الأخير وكان هناك المزيد من البيانات قيد الجلب، نعرض مؤشر تحميل سفلي
                    if (index == requests.length) {
                      return Obx(
                        () => controller.isLoadingMore.value
                            ? const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: TSizes.spaceBtwSections,
                                ),
                                child: Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      );
                    }

                    final request = requests[index];
                    return _buildRequestCard(
                      context,
                      request,
                      dark,
                      controller,
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// بناء بطاقة الطلب المودرن
  Widget _buildRequestCard(
    BuildContext context,
    Map<String, dynamic> request,
    bool dark,
    AdminPaymentController controller,
  ) {
    final String status = request['status'] ?? 'pending';

    Color statusColor = Colors.orange;
    String statusText = "قيد الانتظار";
    if (status == 'approved') {
      statusColor = Colors.green;
      statusText = "مقبول";
    }
    if (status == 'rejected') {
      statusColor = Colors.red;
      statusText = "مرفوض";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
      padding: const EdgeInsets.all(TSizes.md),
      decoration: BoxDecoration(
        color: dark
            ? TColors.darkerGrey.withOpacity(0.4)
            : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? TColors.darkerGrey : Colors.grey.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          // معاينة مصغرة للإيصال المرفوع قابلة للضغط
          GestureDetector(
            onTap: () => _showReceiptDialog(context, request['receiptUrl']),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 70,
                height: 70,
                color: TColors.grey.withOpacity(0.2),
                child: TRoundedImage(
                  imageType: ImageType.network,
                  image: request['receiptUrl'],
                ),
                /*Image.network(
                  request['receiptUrl'] ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, color: Colors.grey),
                ),*/
              ),
            ),
          ),
          const SizedBox(width: TSizes.spaceBtwItems),

          // تفاصيل الطلب رقم الحساب والمستند
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  //"طلب رقم: #${request['orderId']?.toString().substring(0, request['orderId'].toString().length > 8 ? 8 : request['orderId'].toString().length)}...",
                  "طلب رقم: #${request['orderId']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  //"المستخدم: #${request['userId']?.toString().substring(0, request['userId'].toString().length > 6 ? 6 : request['userId'].toString().length)}...",
                  "المستخدم: #${request['userId']}",
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 6),

                // Badge الحالة الملون
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // زر فتح ديلوج التحكم واتخاذ الإجراء (يظهر فقط إذا كان الطلب معلقاً)
          if (status == 'pending')
            IconButton(
              icon: const Icon(Icons.gavel_rounded, color: TColors.primary),
              onPressed: () => _showActionDialog(context, request, controller),
            )
          else
            Icon(
              status == 'approved' ? Icons.check_circle : Icons.cancel,
              color: statusColor.withOpacity(0.5),
            ),
        ],
      ),
    );
  }

  /// ديلوج عرض صورة الإيصال بالكامل (Interactive Image Viewer)
  void _showReceiptDialog(BuildContext context, String? url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                maxScale:
                    5.0, // يتيح تكبير الإيصال حتى 5 أضعاف لقراءة الأرقام بدقة
                child: TRoundedImage(
                  imageType: ImageType.network,
                  image: url,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ديلوج اتخاذ القرار المودرن مع الألوان الأساسية للتطبيق
  void _showActionDialog(
    BuildContext context,
    Map<String, dynamic> request,
    AdminPaymentController controller,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: TColors.primary),
            SizedBox(width: 8),
            Text(
              "مراجعة عملية الدفع",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          "هل قمت بالتحقق من حسابك البنكي وتأكدت من وصول هذا المبلغ بالكامل؟",
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          // زر الرفض
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              controller.resolvePaymentRequest(
                requestId: request['id'],
                orderId: request['orderId'],
                isApproved: false,
              );
            },
            child: const Text(
              "رفض الإيصال",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          // زر التأكيد والقبول باللون الأساسي للتطبيق
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            onPressed: () {
              Navigator.pop(context);
              controller.resolvePaymentRequest(
                requestId: request['id'],
                orderId: request['orderId'],
                isApproved: true,
              );
            },
            child: const Text(
              "تأكيد وقبول الطلب",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}






/*
class AdminPaymentReviewScreen extends StatelessWidget {
  const AdminPaymentReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminPaymentController());
    final bool dark = THelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "مراجعة الحوالات البنكية",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: Column(
        children: [
          /// شريط الفلترة العالمي المشترك ممرر له حالات الفلترة
          Obx(
            () => TModernScrollableFilter<String>(
              options: const ["pending", "approved", "rejected", "all"],
              selectedOption: controller.activeFilter.value,
              labelBuilder: (filter) {
                if (filter == "pending") return "قيد الانتظار";
                if (filter == "approved") return "المقبولة";
                if (filter == "rejected") return "المرفوضة";
                return "الكل";
              },
              iconBuilder: (filter) {
                if (filter == "pending") return Icons.hourglass_empty_rounded;
                if (filter == "approved")
                  return Icons.check_circle_outline_rounded;
                if (filter == "rejected") return Icons.cancel_outlined;
                return Icons.list_alt_rounded;
              },
              onOptionSelected: (filter) =>
                  controller.activeFilter.value = filter,
            ),
          ),

          const SizedBox(height: TSizes.spaceBtwItems),

          /// قائمة عرض الطلبات
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.paymentRequests.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final requests = controller.filteredRequests;
              if (requests.isEmpty) {
                return const Center(
                  child: Text("لا توجد طلبات مراجعة في هذا القسم"),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: TSizes.defaultSpace,
                ),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final request = requests[index];
                  return _buildRequestCard(context, request, dark, controller);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// بناء بطاقة الطلب المودرن
  Widget _buildRequestCard(
    BuildContext context,
    Map<String, dynamic> request,
    bool dark,
    AdminPaymentController controller,
  ) {
    final String status = request['status'] ?? 'pending';

    Color statusColor = Colors.orange;
    String statusText = "قيد الانتظار";
    if (status == 'approved') {
      statusColor = Colors.green;
      statusText = "مقبول";
    }
    if (status == 'rejected') {
      statusColor = Colors.red;
      statusText = "مرفوض";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
      padding: const EdgeInsets.all(TSizes.md),
      decoration: BoxDecoration(
        color: dark
            ? TColors.darkerGrey.withOpacity(0.4)
            : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? TColors.darkerGrey : Colors.grey.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          // معاينة مصغرة للإيصال المرفوع قابلة للضغط
          GestureDetector(
            onTap: () => _showReceiptDialog(context, request['receiptUrl']),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 70,
                height: 70,
                color: TColors.grey.withOpacity(0.2),
                child: Image.network(
                  request['receiptUrl'] ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
          ),
          const SizedBox(width: TSizes.spaceBtwItems),

          // تفاصيل الطلب رقم الحساب والمستند
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "طلب رقم: #${request['orderId']?.toString().substring(0, 8)}...",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "المستخدم: #${request['userId']?.toString().substring(0, 6)}...",
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 6),

                // Badge الحالة الملون
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // زر فتح ديلوج التحكم واتخاذ الإجراء (يظهر فقط إذا كان الطلب معلقاً)
          if (status == 'pending')
            IconButton(
              icon: const Icon(Icons.gavel_rounded, color: TColors.primary),
              onPressed: () => _showActionDialog(context, request, controller),
            )
          else
            Icon(
              status == 'approved' ? Icons.check_circle : Icons.cancel,
              color: statusColor.withOpacity(0.5),
            ),
        ],
      ),
    );
  }

  /// 3️⃣ ديلوج عرض صورة الإيصال بالكامل (Interactive Image Viewer)
  void _showReceiptDialog(BuildContext context, String? url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                // يسمح للآدمن بعمل زووم وتكبير لمشاهدة أرقام الحوالة بدقة
                child: Image.network(url ?? '', fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 4️⃣ ديلوج اتخاذ القرار المودرن مع الألوان الأساسية للتطبيق
  void _showActionDialog(
    BuildContext context,
    Map<String, dynamic> request,
    AdminPaymentController controller,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: TColors.primary),
            SizedBox(width: 8),
            Text(
              "مراجعة عملية الدفع",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          "هل قمت بالتحقق من حسابك البنكي وتأكدت من وصول هذا المبلغ بالكامل؟",
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          // زر الرفض
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              controller.resolvePaymentRequest(
                requestId: request['id'],
                orderId: request['orderId'],
                isApproved: false,
              );
            },
            child: const Text(
              "رفض الإيصال",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          // زر التأكيد والقبول باللون الأساسي للتطبيق
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            onPressed: () {
              Navigator.pop(context);
              controller.resolvePaymentRequest(
                requestId: request['id'],
                orderId: request['orderId'],
                isApproved: true,
              );
            },
            child: const Text(
              "تأكيد وقبول الطلب",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
*/