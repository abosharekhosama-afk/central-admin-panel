import 'package:admin_store_app/features/BankNotification/controller/notification_bank_controller.dart';
import 'package:admin_store_app/features/BankNotification/model/FailedNotificationModel.dart';
import 'package:admin_store_app/features/BankNotification/model/UnmatchedPaymentModel.dart';
import 'package:admin_store_app/features/BankNotification/model/UserTransactionModel.dart';
import 'package:admin_store_app/features/orders/models/order_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class NotificationsBankScreen extends StatelessWidget {
  final NotificationController controller = Get.put(NotificationController());

  NotificationsBankScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColors.primaryBackground,
      body: RefreshIndicator(
        onRefresh: () => controller.refreshCurrentFilter(),
        color: TColors.primary,
        child: CustomScrollView(
          controller:
              controller.scrollController, // ربط مستشعر التمرير الـ Pagination
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            _buildModernAppBar(),
            _buildFilterChips(),
            _buildNotificationsList(),
            _buildLoadingIndicator(),
          ],
        ),
      ),
    );
  }

  // AppBar بتصميم عصري شفاف ثابت
  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFFF0F2F5).withOpacity(0.8),
      flexibleSpace: const FlexibleSpaceBar(
        title: Text(
          "مركز العمليات",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        titlePadding: EdgeInsetsDirectional.only(start: 16, bottom: 16),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.analytics_outlined, color: TColors.primary),
          onPressed: () =>
              Get.snackbar("قريباً", "ميزة الإحصائيات ستتوفر لاحقاً"),
        ),
      ],
    );
  }

  // نظام الفلترة الأفقي المحدث حسب التوزيع الجديد لمتطلباتك
  Widget _buildFilterChips() {
    return SliverToBoxAdapter(
      child: Container(
        height: 60,
        margin: const EdgeInsets.only(bottom: 8),
        child: Obx(
          () => ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: TransactionTypeInfo.values.map((type) {
              final isSelected = controller.currentSubFilter.value == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(_getTypeLabel(type)),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) controller.setSubFilter(type);
                  },
                  selectedColor: TColors.primary.withOpacity(0.15),
                  checkmarkColor: TColors.primary,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isSelected
                          ? TColors.primary.withOpacity(0.5)
                          : Colors.transparent,
                    ),
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? TColors.primary : Colors.black54,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // معالجة عرض القوائم المنفصلة وعمل الفلترة الدقيقة بداخلها بلحظتها
  Widget _buildNotificationsList() {
    return Obx(() {
      final subFilter = controller.currentSubFilter.value;

      // 1. معالجة قائمة العمليات الناجحة (Success Transactions)
      if (controller.currentFilter.value == OperationType.success) {
        final items = controller.successList.where((item) {
          // إذا اختار الأدمن فلتر التأكيد الذكي الضبابي
          if (subFilter == TransactionTypeInfo.autoConfirmedFuzzy) {
            return item.transactionType ==
                TransactionTypeInfo.autoConfirmedFuzzy;
          }

          // إذا اختار الأدمن فلتر التأكيد اليدوي
          if (subFilter == TransactionTypeInfo.manualConfirmed) {
            return item.transactionType == TransactionTypeInfo.manualConfirmed;
          }

          // التبويب الافتراضي الأول: يعرض التأكيد الآلي الفريد بالاسم
          return item.transactionType ==
              TransactionTypeInfo.autoConfirmedUniqueWithName;
        }).toList();

        return _buildSliverListOrEmpty(
          items,
          itemBuilder: (context, index) => _buildSuccessCard(items[index]),
        );
      }

      // 2. معالجة قائمة العمليات الفاشلة (Failed Notifications)
      if (controller.currentFilter.value == OperationType.failed) {
        final items = controller.failedList.where((item) {
          if (subFilter == TransactionTypeInfo.missingAmount) {
            return item.errorType == TransactionTypeInfo.missingAmount;
          }
          return item.errorType == TransactionTypeInfo.systemError;
        }).toList();

        return _buildSliverListOrEmpty(
          items,
          itemBuilder: (context, index) => _buildFailedCard(items[index]),
        );
      }

      // 3. معالجة قائمة العمليات غير المطابقة (Unmatched Payments)
      if (controller.currentFilter.value == OperationType.unmatched) {
        final items = controller.unmatchedList.where((item) {
          if (subFilter == TransactionTypeInfo.unmatchedAmount) {
            return item.transactionType == TransactionTypeInfo.unmatchedAmount;
          }
          if (subFilter == TransactionTypeInfo.unmatchedSenderName) {
            return item.transactionType ==
                TransactionTypeInfo.unmatchedSenderName;
          }
          return item.transactionType == TransactionTypeInfo.manualReview;
        }).toList();

        return _buildSliverListOrEmpty(
          items,
          itemBuilder: (context, index) => _buildUnmatchedCard(items[index]),
        );
      }

      return const SliverToBoxAdapter(child: SizedBox.shrink());
    });
  }

  /*
  Widget _buildNotificationsList() {
    return Obx(() {
      final subFilter = controller.currentSubFilter.value;

      // 1. معالجة قائمة العمليات الناجحة (الإصلاح البرمجي)
      if (controller.currentFilter.value == OperationType.success) {
        final items = controller.successList.where((item) {
          // إذا كان المستخدم ضاغط على تبويب "تأكيد ذكي"
          if (subFilter == TransactionTypeInfo.autoConfirmedFuzzy) {
            return item.transactionType ==
                TransactionTypeInfo.autoConfirmedFuzzy;
          }

          // إذا كان المستخدم ضاغط على تبويب "تأكيد يدوي"
          if (subFilter == TransactionTypeInfo.manualConfirmed) {
            return item.transactionType == TransactionTypeInfo.manualConfirmed;
          }

          // 🌟 الإصلاح: التبويب الافتراضي الأول (التأكيد الآلي)
          // يجب أن يعرض عمليات التأكيد الآلي بجميع أشكالها (سواء مع اسم أو بدونه) لضمان ظهور المستند
          return item.transactionType ==
              TransactionTypeInfo.autoConfirmedUniqueWithName;
        }).toList();

        return _buildSliverListOrEmpty(
          items,
          itemBuilder: (context, index) => _buildSuccessCard(items[index]),
        );
      }

      // 1. معالجة قائمة العمليات الناجحة

      /*if (controller.currentFilter.value == OperationType.success) {
        final items = controller.successList.where((item) {
          if (subFilter == TransactionTypeInfo.autoConfirmedFuzzy) {
            return item.transactionType ==
                TransactionTypeInfo.autoConfirmedFuzzy;
          }
          if (subFilter == TransactionTypeInfo.manualConfirmed) {
            return item.transactionType == TransactionTypeInfo.manualConfirmed;
          }
          return item.transactionType ==
              TransactionTypeInfo
                  .autoConfirmedUniqueWithName; // الافتراضي لـ unique
        }).toList();

        return _buildSliverListOrEmpty(
          items,
          itemBuilder: (context, index) => _buildSuccessCard(items[index]),
        );
      }*/

      // 2. معالجة قائمة العمليات الفاشلة
      if (controller.currentFilter.value == OperationType.failed) {
        final items = controller.failedList.where((item) {
          if (subFilter == TransactionTypeInfo.missingAmount) {
            return item.errorType == TransactionTypeInfo.missingAmount;
          }
          return item.errorType ==
              TransactionTypeInfo.systemError; // الافتراضي لـ SYSTEM_ERROR
        }).toList();

        return _buildSliverListOrEmpty(
          items,
          itemBuilder: (context, index) => _buildFailedCard(items[index]),
        );
      }

      // 3. معالجة قائمة العمليات غير المطابقة
      if (controller.currentFilter.value == OperationType.unmatched) {
        final items = controller.unmatchedList.where((item) {
          if (subFilter == TransactionTypeInfo.unmatchedAmount) {
            return item.transactionType == TransactionTypeInfo.unmatchedAmount;
          }
          if (subFilter == TransactionTypeInfo.unmatchedSenderName) {
            return item.transactionType ==
                TransactionTypeInfo.unmatchedSenderName;
          }
          return item.transactionType == TransactionTypeInfo.manualReview;
        }).toList();

        return _buildSliverListOrEmpty(
          items,
          itemBuilder: (context, index) => _buildUnmatchedCard(items[index]),
        );
      }

      return const SliverToBoxAdapter(child: SizedBox.shrink());
    });
  }
*/
  // دالة مساعدة لمنع تكرار كود الفحص والـ Empty State
  Widget _buildSliverListOrEmpty<T>(
    List<T> items, {
    required Widget Function(BuildContext, int) itemBuilder,
  }) {
    if (items.isEmpty && controller.isLoading.value) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 100),
          child: Center(
            child: CircularProgressIndicator(color: TColors.primary),
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 120),
          child: Center(
            child: Text(
              "لا توجد عمليات تطابق هذا الفلتر حالياً",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        itemBuilder,
        childCount: items.length,
      ),
    );
  }

  // ==================== تصاميم الكروت المنفصلة والمتناسقة بأسلوب Glassmorphism ====================

  // 1. كرت العمليات الناجحة (تم تأكيده آلياً أو ذكياً)
  Widget _buildSuccessCard(UserTransactionModel item) {
    final NotificationController controller =
        Get.find<NotificationController>();
    final String transactionId = item.id ?? '';
    final String orderId = item.orderId ?? ''; // معرف الطلب المربوط بالمعاملة

    return Obx(() {
      final bool isExpanded = controller.expandedTransactionIds.contains(
        transactionId,
      );
      final bool isLoading = controller.loadingOrders[orderId] ?? false;
      final OrderModel? associatedOrder = controller.fetchedOrders[orderId];

      return _buildGlassContainer(
        statusColor: Colors.green,
        statusLabel:
            item.transactionType == TransactionTypeInfo.autoConfirmedFuzzy
            ? "تأكيد ذكي"
            : "تأكيد آلي",
        time: item.completedAt ?? item.date ?? DateTime.now(),
        content: item.description,
        amount: item.amount,
        actions: [
          _buildActionIcon(
            Icons.copy_rounded,
            "نسخ الاسم",
            () => _copyToClipboard(item.senderName),
          ),
          _buildActionIcon(
            isExpanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.assignment_turned_in_outlined,
            "تفاصيل الطلب",
            // 👈 تمرير الـ transactionId ومعه الـ orderId لبدء الجلب الكسلي الذكي
            () => controller.toggleTransactionExpansion(transactionId, orderId),
          ),
        ],
        additionalContent: AnimatedSection(
          isExpanded: isExpanded,
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.green,
                      ),
                    ),
                  ),
                )
              : associatedOrder != null
              ? _buildOrderDetailsComparison(item, associatedOrder)
              : Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    orderId.isEmpty
                        ? "لا يوجد رقم طلب مربوط بهذه المعاملة"
                        : "تعذر جلب تفاصيل الطلب #$orderId",
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ),
        ),
      );
    });
  }

  /*
  Widget _buildSuccessCard(UserTransactionModel item) {
    // استدعاء الكونترولر الخاص بك (تأكد من تغيير الاسم حسب كود مشروعك)
    final NotificationController controller =
        Get.find<NotificationController>();
    final String transactionId =
        item.id ?? ''; // تأكد من وجود معرف فريد للمعاملة

    return Obx(() {
      // التحقق هل الكارت الحالي مفتوح أم لا
      final bool isExpanded = controller.expandedTransactionIds.contains(
        transactionId,
      );

      return _buildGlassContainer(
        statusColor: Colors.green,
        statusLabel:
            item.transactionType == TransactionTypeInfo.autoConfirmedFuzzy
            ? "تأكيد ذكي"
            : "تأكيد آلي",
        time: item.completedAt ?? item.date ?? DateTime.now(),
        content: item.description,
        amount: item.amount,
        actions: [
          _buildActionIcon(
            Icons.copy_rounded,
            "نسخ الاسم",
            () => _copyToClipboard(item.senderName),
          ),
          // تعديل أيقونة تفاصيل الطلب لتصبح تفاعلية
          _buildActionIcon(
            isExpanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.assignment_turned_in_outlined,
            "تفاصيل الطلب",
            () => controller.toggleTransactionExpansion(transactionId),
          ),
        ],
        // ✨ هنا نقوم بحقن البيانات الإضافية لتظهر وتختفي بسلاسة داخل الحاوية الزجاجية
        additionalContent: AnimatedSection(
          isExpanded: isExpanded,
          child: _buildOrderDetailsComparison(item),
        ),
      );
    });
  }
*/
  /* Widget _buildSuccessCard(UserTransactionModel item) {
    return _buildGlassContainer(
      statusColor: Colors.green,
      statusLabel:
          item.transactionType == TransactionTypeInfo.autoConfirmedFuzzy
          ? "تأكيد ذكي"
          : "تأكيد آلي",
      time: item.completedAt ?? item.date ?? DateTime.now(),
      content: item.description,
      amount: item.amount,
      actions: [
        _buildActionIcon(
          Icons.copy_rounded,
          "نسخ الاسم",
          () => _copyToClipboard(item.senderName),
        ),
        _buildActionIcon(
          Icons.assignment_turned_in_outlined,
          "تفاصيل الطلب",
          () => Get.snackbar("رقم الطلب", item.orderId),
        ),
      ],
    );
  }*/

  // 2. كرت العمليات الفاشلة نظامياً (بيانات ناقصة أو خطأ سيرفر)
  Widget _buildFailedCard(FailedNotificationModel item) {
    final isMissing = item.errorType == TransactionTypeInfo.missingAmount;
    return _buildGlassContainer(
      statusColor: Colors.red,
      statusLabel: isMissing ? "بيانات ناقصة" : "خطأ نظام",
      time: item.receivedAt ?? DateTime.now(),
      content: "${item.errorMessage}\n\nالنص الخام:\n${item.rawText}",
      subContent:
          "الاسم المستخرج: ${item.extractedName} | الحالة: ${item.status}",
      actions: [
        _buildActionIcon(
          Icons.copy_all_rounded,
          "نسخ النص الخام",
          () => _copyToClipboard(item.rawText),
        ),
        _buildActionIcon(
          Icons.build_circle_outlined,
          "حل المشكلة",
          () => Get.snackbar("إجراء", "تحويل المعاملة للفحص اليدوي"),
        ),
      ],
    );
  }

  // 3. كرت العمليات غير المطابقة (مبلغ خطأ، اسم غير مطابق، فحص يدوي)
  Widget _buildUnmatchedCard(UnmatchedPaymentModel item) {
    String label = "مراجعة يدوية";
    if (item.transactionType == TransactionTypeInfo.unmatchedAmount)
      label = "مبلغ غير مطابق";
    if (item.transactionType == TransactionTypeInfo.unmatchedSenderName)
      label = "اسم غير مطابق";

    return _buildGlassContainer(
      statusColor: Colors.orange,
      statusLabel: label,
      time: item.createdAt ?? DateTime.now(),
      content: "المرسل من البنك: ${item.senderFromBank}\nالنص: ${item.rawText}",
      amount: item.amount,
      actions: [
        _buildActionIcon(
          Icons.copy_rounded,
          "نسخ اسم البنك",
          () => _copyToClipboard(item.senderFromBank),
        ),
        _buildActionIcon(Icons.person_search_rounded, "بحث عن العميل", () {
          controller.searchAndMatchOrder(
            unmatchedDocId: item.id, // معرف مستند المعاملة الحالية
            bankAmount: item.amount, // المبلغ المطالب بالبحث عنه
            bankSenderName:
                item.senderFromBank, // اسم العميل الوارد في الحوالة البنكية
            bankTextRow: item.rawText,
          );
        }),
      ],
    );
  }

  // ==================== قوالب التصميم والعناصر المشتركة للمظهر العصري ====================

  // قالب الـ Glassmorphism الموحد هندسياً لكافة الحالات
  Widget _buildGlassContainer({
    required Color statusColor,
    required String statusLabel,
    required DateTime time,
    required String content,
    String? subContent,
    double? amount,
    required List<Widget> actions,
    AnimatedSection? additionalContent,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                DateFormat('yyyy-MM-dd | hh:mm a').format(time),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (subContent != null) ...[
            const SizedBox(height: 8),
            Text(
              subContent,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],

          if (controller.currentFilter.value == OperationType.success &&
              additionalContent != null) ...[
            additionalContent,
          ],
          const Divider(height: 32, thickness: 0.8),
          Row(
            children: [
              ...actions,
              const Spacer(),
              if (amount != null)
                Text(
                  "$amount ILS",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: TColors.primary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, String tooltip, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(
        color: TColors.primary.withOpacity(0.05),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, size: 18, color: TColors.primary),
        onPressed: onTap,
        tooltip: tooltip,
        splashRadius: 20,
        constraints: const BoxConstraints(),
        padding: const EdgeInsets.all(8),
      ),
    );
  }

  Widget _buildOrderDetailsComparison(
    UserTransactionModel item,
    OrderModel order,
  ) {
    final bool isDark = Get.isDarkMode;

    // فحص تشابه الأسماء لتسهيل المقارنة البصرية على المشرف
    final bool isNameMatched = (item.senderName ?? '')
        .toLowerCase()
        .trim()
        .contains((order.senderName ?? '').toLowerCase().trim());

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? TColors.darkContainer.withOpacity(0.5)
            : TColors.lightGrey.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? TColors.borderDark : TColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.compare_arrows_rounded,
                size: 18,
                color: TColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                "مطابقة تفاصيل المعاملة والطلب",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? TColors.textWhite : TColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. بيانات البنك المرسلة
              Expanded(
                child: _buildDataColumn(
                  title: "بيانات البنك المرسلة",
                  icon: Icons.account_balance_rounded,
                  iconColor: TColors.primary,
                  details: [
                    "المرسل: ${item.senderName ?? 'غير متوفر'}",
                    "المرجع: ${item.orderId ?? 'لا يوجد'}",
                    "القيمة: ${item.amount} ILS",
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // 2. البيانات المخزنة في الطلب
              Expanded(
                child: _buildDataColumn(
                  title: "البيانات المخزنة بالطلب",
                  icon: Icons.shopping_bag_outlined,
                  iconColor: isNameMatched ? Colors.green : TColors.primary,
                  details: [
                    "العميل: ${order.senderName ?? 'غير متوفر'}",
                    "رقم الطلب: #${order.id}",
                    "المجموع: ${order.totalAmount} ILS",
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /*
  Widget _buildOrderDetailsComparison(
    UserTransactionModel item,
    OrderModel order,
  ) {
    final bool isDark = Get.isDarkMode;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? TColors.darkContainer.withOpacity(0.5)
            : TColors.lightGrey.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? TColors.borderDark : TColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          Row(
            children: [
              Icon(
                Icons.compare_arrows_rounded,
                size: 18,
                color: TColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                "مطابقة تفاصيل المعاملة والطلب",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? TColors.textWhite : TColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // جدول مقارنة مرن (بيانات البنك مقابل بيانات النظام)
          Row(
            children: [
              // 1. بيانات البنك المرسلة
              Expanded(
                child: _buildDataColumn(
                  title: "بيانات البنك المرسلة",
                  icon: Icons.account_balance_rounded,
                  iconColor: TColors.primary,
                  details: [
                    "المرسل: ${item.senderName ?? 'غير متوفر'}",
                    "المرجع: ${item.orderId ?? 'لا يوجد'}",
                    "القيمة: ${item.amount} ILS",
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // 2. البيانات المخزنة في الطلب
              Expanded(
                child: _buildDataColumn(
                  title: "البيانات المخزنة بالطلب",
                  icon: Icons.shopping_bag_outlined,
                  iconColor: TColors.primary,
                  details: [
                    "العميل: ${order.senderName ?? 'غير متوفر'}",
                    "رقم الطلب: #${order.id}",
                    "المجموع: ${order.totalAmount} ILS",
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
*/
  // بناء عمود البيانات الفرعي النظيف
  Widget _buildDataColumn({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<String> details,
  }) {
    final bool isDark = Get.isDarkMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: TColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...details.map(
          (text) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? TColors.textWhite.withOpacity(0.8)
                    : TColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ),
      ],
    );
  }

  // مؤشر التحميل السفلي للـ Pagination المستمر عند السكرول
  Widget _buildLoadingIndicator() {
    return SliverToBoxAdapter(
      child: Obx(() {
        if (controller.isLoading.value &&
            (controller.successList.isNotEmpty ||
                controller.failedList.isNotEmpty ||
                controller.unmatchedList.isNotEmpty)) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: TColors.primary,
                ),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }

  void _copyToClipboard(String text) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    Get.rawSnackbar(
      message: "تم نسخ النص بنجاح",
      duration: const Duration(seconds: 1),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.black87,
    );
  }

  String _getTypeLabel(TransactionTypeInfo type) {
    switch (type) {
      case TransactionTypeInfo.autoConfirmedUniqueWithName:
        return "تأكيد آلي";
      case TransactionTypeInfo.autoConfirmedFuzzy:
        return "تأكيد ذكي";
      case TransactionTypeInfo.manualConfirmed:
        return "تأكيد يدوي";
      case TransactionTypeInfo.unmatchedAmount:
        return "مبلغ غير مطابق";
      case TransactionTypeInfo.unmatchedSenderName:
        return "اسم غير مطابق";
      case TransactionTypeInfo.manualReview:
        return "مراجعة يدوية";
      case TransactionTypeInfo.missingAmount:
        return "بيانات ناقصة";
      case TransactionTypeInfo.systemError:
        return "خطأ نظام";
    }
  }
}

class AnimatedSection extends StatelessWidget {
  final bool isExpanded;
  final Widget child;

  const AnimatedSection({
    super.key,
    required this.isExpanded,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: isExpanded
          ? child
          : const SizedBox(width: double.infinity, height: 0),
    );
  }
}




















/*
class NotificationsBankScreen extends StatelessWidget {
  // حقن الكنترولر باستخدام GetX
  final NotificationController controller = Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Obx(() {
        // حالة التحميل
        if (controller.isLoading.value &&
            controller.filteredNotifications.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.blue),
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildModernAppBar(),
            _buildFilterChips(),
            _buildNotificationsList(),
          ],
        );
      }),
    );
  }

  // AppBar بتصميم عصري شفاف
  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFFF0F2F5).withOpacity(0.8),
      flexibleSpace: const FlexibleSpaceBar(
        title: Text(
          "مركز العمليات",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        titlePadding: EdgeInsetsDirectional.only(start: 16, bottom: 16),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.analytics_outlined, color: Colors.blue),
          onPressed: () =>
              Get.snackbar("قريباً", "ميزة الإحصائيات ستتوفر لاحقاً"),
        ),
      ],
    );
  }

  // نظام الفلترة الأفقي باستخدام Obx لتحديث الحالة
  Widget _buildFilterChips() {
    return SliverToBoxAdapter(
      child: Container(
        height: 60,
        margin: const EdgeInsets.only(bottom: 8),
        child: Obx(
          () => ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: NotificationType.values.map((type) {
              final isSelected = controller.currentFilter == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(_getTypeLabel(type)),
                  selected: isSelected,
                  onSelected: (val) => controller.setFilter(val ? type : null),
                  selectedColor: Colors.blue.withOpacity(0.2),
                  checkmarkColor: Colors.blue,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? Colors.blue : Colors.transparent,
                    ),
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.blue : Colors.black54,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // قائمة الإشعارات
  Widget _buildNotificationsList() {
    return Obx(() {
      final items = controller.filteredNotifications;

      if (items.isEmpty) {
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 100),
            child: Center(
              child: Text(
                "لا توجد عمليات مسجلة حالياً",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        );
      }

      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildNotificationCard(items[index]),
          childCount: items.length,
        ),
      );
    });
  }

  // كرت الإشعار بتصميم "Glassmorphism"
  Widget _buildNotificationCard(BankNotification item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusBadge(item.type),
              Text(
                DateFormat('hh:mm a').format(item.createdAt),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.rawText,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Divider(height: 32, thickness: 0.8),
          Row(
            children: [
              _buildActionIcon(Icons.copy_rounded, "نسخ النص", () {
                Clipboard.setData(ClipboardData(text: item.rawText));
                Get.rawSnackbar(
                  message: "تم نسخ النص بنجاح",
                  duration: const Duration(seconds: 1),
                  snackPosition: SnackPosition.BOTTOM,
                );
              }),
              _buildActionIcon(Icons.copy_rounded, "نسخ النص", () {
                Clipboard.setData(ClipboardData(text: item.senderName));
                Get.rawSnackbar(
                  message: "تم نسخ النص بنجاح",
                  duration: const Duration(seconds: 1),
                  snackPosition: SnackPosition.BOTTOM,
                );
              }),
              _buildActionIcon(
                Icons.person_search_rounded,
                "بحث عن العميل",
                () {},
              ),
              _buildActionIcon(
                Icons.check_circle_outline_rounded,
                "تأكيد يدوي",
                () {
                  // استدعاء دالة المعالجة من الكنترولر
                  controller.deleteNotification(item.id);
                },
              ),
              const Spacer(),
              if (item.amount != null)
                Text(
                  "${item.amount} ILS",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.blueAccent,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, String tooltip, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, size: 20, color: Colors.blue[700]),
        onPressed: onTap,
        tooltip: tooltip,
        splashRadius: 22,
      ),
    );
  }

  // تحويل الـ Enum إلى نص عربي مفهوم
  String _getTypeLabel(NotificationType type) {
    switch (type) {
      case NotificationType.autoConfirmedUnique:
        return "تأكيد آلي";
      case NotificationType.autoConfirmedFuzzy:
        return "تأكيد ذكي";
      case NotificationType.unmatchedAmount:
        return "مبلغ غير مطابق";
      case NotificationType.ambiguousMultipleAmounts:
        return "عمليات متكررة";
      case NotificationType.missingAmount:
        return "بيانات ناقصة";
      case NotificationType.systemError:
        return "خطأ نظام";
    }
  }

  Widget _buildStatusBadge(NotificationType type) {
    Color color = Colors.grey;
    if (type == NotificationType.autoConfirmedUnique) color = Colors.green;
    if (type == NotificationType.autoConfirmedFuzzy) color = Colors.teal;
    if (type == NotificationType.unmatchedAmount) color = Colors.orange;
    if (type == NotificationType.missingAmount) color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _getTypeLabel(type),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
*/