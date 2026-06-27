import 'package:admin_store_app/core/common/widgets/chips/TModernScrollableFilter.dart';
import 'package:admin_store_app/features/AdminRequests/controller/CancellationController.dart';
import 'package:admin_store_app/features/AdminRequests/screen/AdminProcessCancellationScreen.dart';
import 'package:admin_store_app/features/AdminRequests/server/CancellationRemoteDataSourceImpl.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminRequestsDashboardScreen extends StatelessWidget {
  const AdminRequestsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CancellationController controller = Get.put(
      CancellationController(CancellationRemoteDataSourceImpl()),
    );

    final bool dark = THelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC), // خلفيات عصرية (Slate)
      appBar: AppBar(
        title: Text(
          'طلبات الإدارة المعلقة',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Container(
              decoration: BoxDecoration(
                color: dark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  color: dark ? Colors.white : Colors.black87,
                ),
                onPressed: () => controller.fetchReviewRequests(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// شريط الفلترة المطور (Advanced Filter Bar)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Obx(
              () => TModernScrollableFilter<ReviewFilter>(
                options: const [
                  ReviewFilter.all,
                  ReviewFilter.cancellations,
                  ReviewFilter.returns,
                ],
                selectedOption: controller.currentFilter.value,
                labelBuilder: (filter) {
                  // 🟢 تم تعديل المسميات لتطابق النوع الفعلي للـ Enum بدلاً من خلطها بحالات الدفع
                  if (filter == ReviewFilter.all) return "الكل";
                  if (filter == ReviewFilter.cancellations)
                    return "طلبات الإلغاء";
                  if (filter == ReviewFilter.returns) return "طلبات الإرجاع";
                  return "";
                },
                iconBuilder: (filter) {
                  if (filter == ReviewFilter.all)
                    return Icons.grid_view_rounded;
                  if (filter == ReviewFilter.cancellations)
                    return Icons.no_sim_rounded;
                  if (filter == ReviewFilter.returns)
                    return Icons.assignment_return_rounded;
                  return Icons.list_alt_rounded;
                },
                onOptionSelected: (filter) => controller.applyFilter(filter),
              ),
            ),
          ),

          const SizedBox(height: TSizes.spaceBtwItems),

          /// عرض قائمة الطلبات بالستايل المودرن
          Expanded(
            child: Obx(() {
              if (controller.isListLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: TColors.primary),
                );
              }

              if (controller.filteredRequests.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 64,
                        color: TColors.primary.withOpacity(0.4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد طلبات معلقة حالياً 🎉',
                        style: TextStyle(
                          color: dark ? Colors.grey[400] : Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.filteredRequests.length,
                itemBuilder: (context, index) {
                  final request = controller.filteredRequests[index];
                  return _buildUltraModernCard(context, request, dark);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// بناء بطاقة طلب فائقة الحداثة (Premium Glassmorphic Design)
  Widget _buildUltraModernCard(
    BuildContext context,
    Map<String, dynamic> request,
    bool dark,
  ) {
    final bool isCancelType = request['requestType'] == 'cancel_prepared_item';

    // إعدادات الألوان الأنيقة بناءً على نوع العملية
    final Color typeColor = isCancelType
        ? const Color(0xFFEF4444)
        : const Color(0xFFF59E0B);
    final IconData typeIcon = isCancelType
        ? Icons.cancel_presentation_rounded
        : Icons.cached_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        // استخدام خلفيات زجاجية مبطنة ناعمة بدلاً من اللون الرمادي المصمت القديم
        color: dark ? const Color(0xFF1E293B).withOpacity(0.6) : Colors.white,
        borderRadius: BorderRadius.circular(24), // زوايا أكثر انحناءً ومودرن
        border: Border.all(
          color: dark
              ? const Color(0xFF334155).withOpacity(0.5)
              : Colors.grey.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: dark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _navigateToProcessScreen(request),
            splashColor: TColors.primary.withOpacity(0.05),
            highlightColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  /// 1. الجانب الأيمن: أيقونة دالة على نوع الطلب بشكل مودرن دائرى
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(typeIcon, color: typeColor, size: 26),
                  ),
                  const SizedBox(width: 16),

                  /// 2. الوسط: تفاصيل الطلب مع توزيع بصري ذكي وعصري
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request['itemName'] ?? 'منتج غير مسمى',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: dark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'ID: #${request['id']}',
                          style: TextStyle(
                            color: dark ? Colors.grey[400] : Colors.grey[600],
                            fontSize: 11,
                            fontFamily:
                                'Courier', // يعطي شكل كود احترافي للأرقام
                          ),
                        ),
                        const SizedBox(height: 8),

                        /// صف الـ Badges (الأوسمة الصغيرة الملونة)
                        Row(
                          children: [
                            // وسام نوع العملية
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: typeColor.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isCancelType ? 'إلغاء تجهيز' : 'إرجاع واسترداد',
                                style: TextStyle(
                                  color: typeColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // وسام السعر الأخضر الزمردي المميز
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF10B981,
                                ).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${request['itemTotalAmount']} ₪',
                                style: const TextStyle(
                                  color: Color(0xFF10B981),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  /// 3. الجانب الأيسر: سهم الانتقال المودرن داخل دائرة خفيفة
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: dark
                          ? Colors.white.withOpacity(0.04)
                          : Colors.black.withOpacity(0.02),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: dark ? Colors.grey[400] : Colors.grey[500],
                      size: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// دالة مستقلة للانتقال لشاشة المعالجة لتنظيف الكود من الحشو
  void _navigateToProcessScreen(Map<String, dynamic> request) {
    Get.to(
      () => AdminProcessCancellationScreen(
        reviewRequestId: request['id'],
        storeOrderId: request['orderId'],
        productId: request['itemId'],
        productName: request['itemName'] ?? '',
        totalAmount: double.parse((request['itemTotalAmount'] ?? 0).toString()),
        requestType: request['requestType'],
      ),
    );
  }
}

/*
class AdminRequestsDashboardScreen extends StatelessWidget {
  const AdminRequestsDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CancellationController controller = Get.put(
      CancellationController(CancellationRemoteDataSourceImpl()),
    );

    return Scaffold(
      backgroundColor: TColors.primaryBackground,
      appBar: AppBar(
        title: const Text(
          'طلبات الإدارة المعلقة',
          style: TextStyle(
            color: TColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: TColors.textPrimary),
            onPressed: () => controller.fetchReviewRequests(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // شريط الفلترة المطور (Advanced Filter Bar)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Obx(
                () => TModernScrollableFilter(
                  options: [
                    ReviewFilter.all,
                    ReviewFilter.cancellations,
                    ReviewFilter.returns,
                  ],
                  selectedOption: controller.currentFilter.value,
                  labelBuilder: (filter) {
                    if (filter == ReviewFilter.all) return "قيد الانتظار";
                    if (filter == ReviewFilter.cancellations) {
                      return "المقبولة";
                    }
                    if (filter == ReviewFilter.returns) return "المرفوضة";
                    return "";
                  },
                  iconBuilder: (filter) {
                    if (filter == ReviewFilter.all) {
                      return Icons.hourglass_empty_rounded;
                    }
                    if (filter == ReviewFilter.cancellations) {
                      return Icons.check_circle_outline_rounded;
                    }
                    if (filter == ReviewFilter.returns) {
                      return Icons.cancel_outlined;
                    }
                    return Icons.list_alt_rounded;
                  },

                  onOptionSelected: (filter) {
                    controller.applyFilter(filter);
                  },
                ),
              ),
            ),
          ),

          // عرض القائمة المعلقة تزامناً مع حالة الفلتر
          Expanded(
            child: Obx(() {
              if (controller.isListLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: TColors.primary),
                );
              }

              if (controller.filteredRequests.isEmpty) {
                return const Center(
                  child: Text(
                    'لا توجد طلبات في هذا القسم حالياً 🎉',
                    style: TextStyle(
                      color: TColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: controller.filteredRequests.length,
                itemBuilder: (context, index) {
                  final request = controller.filteredRequests[index];
                  final bool isCancelType =
                      request['requestType'] == 'cancel_prepared_item';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: TColors.softGrey,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF334155).withOpacity(0.4),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      title: Text(
                        request['itemName'] ?? 'منتج غير مسمى',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'كود المستند: ${request['id']}',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCancelType
                                        ? Colors.red.withOpacity(0.12)
                                        : Colors.amber.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isCancelType
                                        ? 'إلغاء قيد التجهيز'
                                        : 'إرجاع واسترداد قيمته',
                                    style: TextStyle(
                                      color: isCancelType
                                          ? Colors.redAccent
                                          : Colors.amberAccent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'المبلغ: ${request['itemTotalAmount']} ₪',
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Color(0xFF6366F1),
                        size: 16,
                      ),
                      onTap: () {
                        // الانتقال لشاشة اتخاذ القرار وتمرير البيانات المستخرجة من المستند الجديد مباشرة
                        Get.to(
                          () => AdminProcessCancellationScreen(
                            reviewRequestId: request['id'],
                            storeOrderId:
                                request['orderId'], // ربطه بالسيرفر للـ storeOrderId المستهدف بالتحديث
                            productId: request['itemId'],
                            productName: request['itemName'] ?? '',
                            totalAmount: double.parse(
                              (request['itemTotalAmount'] ?? 0).toString(),
                            ),
                            requestType: request['requestType'],
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
*/
/*
  /*Row(
                  children: [
                    _buildFilterChip(
                      controller,
                      ReviewFilter.all,
                      'الكل (${controller.allRequests.length})',
                    ),
                    const SizedBox(width: 10),
                    _buildFilterChip(
                      controller,
                      ReviewFilter.cancellations,
                      'طلبات إلغاء قيد التجهيز',
                    ),
                    const SizedBox(width: 10),
                    _buildFilterChip(
                      controller,
                      ReviewFilter.returns,
                      'طلبات إرجاع مشحونة',
                    ),
                  ],
                ),*/

  Widget _buildFilterChip(
    CancellationController controller,
    ReviewFilter filter,
    String title,
  ) {
    final bool isSelected = controller.currentFilter.value == filter;
    return ChoiceChip(
      label: Text(title),
      selected: isSelected,
      selectedColor: TColors.primary.withOpacity(0.15),
      backgroundColor: Colors.white,
      checkmarkColor: TColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected
              ? TColors.primary.withOpacity(0.5)
              : Colors.transparent,
        ),
      ),
      side: BorderSide(
        color: isSelected
            ? TColors.primary.withOpacity(0.5)
            : Colors.transparent,
      ),
      onSelected: (bool selected) {
        if (selected) controller.applyFilter(filter);
      },
      labelStyle: TextStyle(
        color: isSelected ? TColors.primary : Colors.black54,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
      ),
    );
  }

*/
