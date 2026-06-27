import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/features/orders/controllers/store_order_controller.dart';
import 'package:admin_store_app/features/orders/models/store_orders_model.dart';
import 'package:admin_store_app/features/stores/models/cart_item_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class OrderDetailScreen extends StatelessWidget {
  final StoreOrdersModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final controller = StoreOrderController.instance;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB), // لون خلفية هادئ وعصري
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: Colors.black,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "تفاصيل الطلب #${order.mainOrderId}",
          style: const TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        final currentOrder = controller.allStoreOrders.firstWhere(
          (o) => o.mainOrderId == order.mainOrderId,
          orElse: () => order, // في حال لم يجدها (لحظياً) استخدم النسخة الممرة
        );

        return SingleChildScrollView(
          child: Column(
            children: [
              // --- قسم ملخص حالة الطلب العلوي ---
              _buildHeaderStatus(currentOrder),

              Padding(
                padding: const EdgeInsets.all(TSizes.defaultSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "العناصر المطلوبة",
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          "${order.items?.length ?? 0} منتجات",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: TSizes.spaceBtwItems),

                    // قائمة المنتجات بتصميم البطاقات الحديثة
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: currentOrder.items?.length ?? 0,
                      itemBuilder: (_, index) {
                        return _buildModernItemCard(
                          currentOrder.items![index],
                          context,
                          currentOrder,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // الهيدر العلوي الذي يعطي طابع التطبيقات العالمية
  Widget _buildHeaderStatus(StoreOrdersModel updatedOrder) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          // كود التسليم بتصميم "التذكرة الرقمية"
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: TColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: TColors.primary.withOpacity(0.1)),
            ),
            child: Column(
              children: [
                const Text(
                  "كود التحقق من التسليم",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // عرض الكود بخط عريض ومتباعد
                    Text(
                      order.pickupCode ?? "----", // افترضت وجود حقل بهذا الاسم
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: TColors.primary,
                      ),
                    ),
                    const SizedBox(width: 15),
                    // زر نسخ الكود
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: order.pickupCode ?? ""),
                        );
                        TLoaders.successSnackBar(
                          title: "تم النسخ",
                          message: "تم نسخ كود التسليم بنجاح",
                        );
                      },
                      icon: const Icon(
                        Iconsax.copy,
                        size: 20,
                        color: TColors.primary,
                      ),
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // تاريخ الطلب والحالة
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.calendar, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                "تاريخ الطلب: ${order.orderDate.toString().split(' ')[0]}",
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildStatusBadge(ItemStatus.pending),
        ],
      ),
    );
  }

  /*
  Widget _buildHeaderStatus(StoreOrdersModel updatedOrder) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 35,
            backgroundColor: Color(0xFFEEF2FF),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 35,
              color: TColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "تاريخ الطلب: ${order.orderDate.toString().split(' ')[0]}",
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 8),
          _buildStatusBadge(
            ItemStatus.pending,
          ), // يمكن تمرير حالة الطلب الكلية هنا
        ],
      ),
    );
  }
*/
  Widget _buildModernItemCard(
    CartItemModel item,
    BuildContext context,
    StoreOrdersModel updatedOrder,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // صورة المنتج مع زوايا ناعمة جداً
                  TRoundedImage(
                    imageType: ImageType.network,
                    image: item.image,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    borderRadius: 20,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.layers_outlined,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "الكمية: ${item.quantity}",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildStatusBadge(item.itemStatus),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // منطقة تتبع الحالة مع خلفية باهتة
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              color: const Color(0xFFF9FAFB),
              child: Column(
                children: [
                  _buildModernStepper(item.itemStatus),
                  const SizedBox(height: 20),
                  if (_getNextActionStatus(item.itemStatus) != null)
                    _buildActionButton(item, updatedOrder),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernStepper(ItemStatus currentStatus) {
    // تحديد الخطوات
    final steps = ["جديد", "تجهيز", "جاهز"];
    int currentStepIndex = 0;
    if (currentStatus == ItemStatus.accepted) currentStepIndex = 1;
    if (currentStatus == ItemStatus.readyForPickup) currentStepIndex = 2;

    return Row(
      children: List.generate(steps.length, (index) {
        bool isCompleted = index < currentStepIndex;
        bool isCurrent = index == currentStepIndex;

        return Expanded(
          child: Row(
            children: [
              // الدوائر المحسنة
              Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted || isCurrent
                          ? TColors.primary
                          : Colors.grey[200],
                      border: isCurrent
                          ? Border.all(
                              color: TColors.primary.withOpacity(0.2),
                              width: 4,
                            )
                          : null,
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.circle,
                      size: isCompleted ? 14 : 8,
                      color: isCompleted || isCurrent
                          ? Colors.white
                          : Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    steps[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isCurrent
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isCurrent ? TColors.primary : Colors.grey,
                    ),
                  ),
                ],
              ),
              // الخطوط الواصلة
              if (index != steps.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.only(
                      bottom: 16,
                      left: 4,
                      right: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: isCompleted ? TColors.primary : Colors.grey[200],
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildActionButton(CartItemModel item, StoreOrdersModel currentOrder) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _getActionColor(item.itemStatus).withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _getActionColor(item.itemStatus),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        onPressed: () => _handleStatusChange(item, currentOrder),
        child: Text(
          _getActionText(item.itemStatus),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  // --- دوال مساعدة محدثة بصرياً ---

  Widget _buildStatusBadge(ItemStatus status) {
    Color color;
    String text;
    switch (status) {
      case ItemStatus.pending:
        color = Colors.blue;
        text = "طلب جديد";
        break;
      case ItemStatus.accepted:
        color = Colors.orange;
        text = "قيد التجهيز";
        break;
      case ItemStatus.readyForPickup:
        color = Colors.green;
        text = "جاهز للاستلام";
        break;
      case ItemStatus.rejected:
        color = Colors.red;
        text = "مرفوض";
        break;
      case ItemStatus.shipped:
        color = Colors.pink;
        text = "تم الاستلام";
        break;
      default:
        color = Colors.grey;
        text = "غير معروف";
    }

    return UnconstrainedBox(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دوال المنطق بقيت كما هي لضمان عمل التطبيق
  String _getActionText(ItemStatus status) {
    if (status == ItemStatus.pending) return "قبول وتجهيز المنتج";
    if (status == ItemStatus.accepted) return "تأكيد جاهزية المنتج";
    return "";
  }

  ItemStatus? _getNextActionStatus(ItemStatus status) {
    if (status == ItemStatus.pending) return ItemStatus.accepted;
    if (status == ItemStatus.accepted) return ItemStatus.readyForPickup;
    return null;
  }

  Color _getActionColor(ItemStatus status) {
    return status == ItemStatus.pending
        ? TColors.primary
        : const Color(0xFFF59E0B);
  }

  void _handleStatusChange(CartItemModel item, StoreOrdersModel currentOrder) {
    final nextStatus = _getNextActionStatus(item.itemStatus);
    if (item.itemStatus == ItemStatus.pending) {
      Get.defaultDialog(
        title: "معالجة المنتج",
        titleStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        middleText: "هل تريد البدء في تجهيز هذا المنتج؟",
        textConfirm: "تأكيد القبول",
        textCancel: "رفض",
        confirmTextColor: Colors.white,
        buttonColor: TColors.primary,
        onConfirm: () {
          Get.back();
          StoreOrderController.instance.changeStatus(
            order.storeId,
            order.mainOrderId,
            item.productId,
            ItemStatus.accepted,
          );
        },
        onCancel: () {
          StoreOrderController.instance.changeStatus(
            order.storeId,
            order.mainOrderId,
            item.productId,
            ItemStatus.rejected,
          );
        },
      );
    } else if (nextStatus != null) {
      StoreOrderController.instance.changeStatus(
        order.storeId,
        order.mainOrderId,
        item.productId,
        nextStatus,
      );
    }
  }
}














/*
class OrderDetailScreen extends StatelessWidget {
  final StoreOrdersModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // خلفية فاتحة لتمييز البطاقات
      appBar: AppBar(
        title: Text(
          "طلب #${order.mainOrderId}",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // قسم ملخص الطلب
              // _buildOrderSummaryCard(context),
              const SizedBox(height: TSizes.spaceBtwSections),

              Text(
                "المنتجات المطلوبة (${order.items?.length ?? 0})",
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: TSizes.spaceBtwItems),

              // قائمة المنتجات المحسنة
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.items?.length ?? 0,
                itemBuilder: (_, index) {
                  final item = order.items![index];
                  return _buildEnhancedItemCard(item, context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedItemCard(CartItemModel item, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: TSizes.md),
      padding: const EdgeInsets.all(TSizes.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              TRoundedImage(
                imageType: ImageType.network,
                image: item.image,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                borderRadius: 12,
              ),
              const SizedBox(width: TSizes.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title ?? "",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "الكمية: ${item.quantity}",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    _buildStatusBadge(item.itemStatus), // وسام الحالة الملون
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(height: 1),
          ),

          // نظام تتبع الحالة (Stepper)
          _buildItemStepper(item.itemStatus),

          const SizedBox(height: 15),

          // زر الإجراء الذكي - يظهر فقط إذا كان هناك خطوة تالية
          if (_getNextActionStatus(item.itemStatus) != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _getActionColor(item.itemStatus),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _handleStatusChange(item),
                child: Text(_getActionText(item.itemStatus)),
              ),
            ),
        ],
      ),
    );
  }

  // مؤشر الحالة (Stepper) الصغير
  Widget _buildItemStepper(ItemStatus currentStatus) {
    bool isProcessing =
        currentStatus == ItemStatus.accepted ||
        currentStatus == ItemStatus.readyForPickup;
    bool isReady = currentStatus == ItemStatus.readyForPickup;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _stepperDot("جديد", true),
        _stepperLine(isProcessing),
        _stepperDot("تجهيز", isProcessing),
        _stepperLine(isReady),
        _stepperDot("جاهز", isReady),
      ],
    );
  }

  Widget _stepperDot(String label, bool active) {
    return Column(
      children: [
        Icon(
          active ? Icons.check_circle : Icons.radio_button_unchecked,
          color: active ? TColors.primary : Colors.grey[300],
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: active ? Colors.black : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _stepperLine(bool active) => Expanded(
    child: Container(
      height: 2,
      color: active ? TColors.primary : Colors.grey[200],
      margin: const EdgeInsets.only(bottom: 15),
    ),
  );

  // تحديد الإجراء القادم بناءً على الحالة الحالية
  String _getActionText(ItemStatus status) {
    if (status == ItemStatus.pending) return "قبول وتجهيز المنتج";
    if (status == ItemStatus.accepted) return "تأكيد جاهزية المنتج";
    return "";
  }

  ItemStatus? _getNextActionStatus(ItemStatus status) {
    if (status == ItemStatus.pending) return ItemStatus.accepted;
    if (status == ItemStatus.accepted) return ItemStatus.readyForPickup;
    return null; // لا يوجد خطوة تالية
  }

  Color _getActionColor(ItemStatus status) {
    if (status == ItemStatus.pending) return TColors.primary;
    return Colors.orange;
  }

  // وسام الحالة العلوي
  Widget _buildStatusBadge(ItemStatus status) {
    Color color = Colors.grey;
    String text = "غير معروف";
    if (status == ItemStatus.pending) {
      color = Colors.blue;
      text = "جديد";
    }
    if (status == ItemStatus.accepted) {
      color = Colors.orange;
      text = "قيد التجهيز";
    }
    if (status == ItemStatus.readyForPickup) {
      color = Colors.green;
      text = "جاهز";
    }
    if (status == ItemStatus.rejected) {
      color = Colors.red;
      text = "مرفوض";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _handleStatusChange(CartItemModel item) {
    final nextStatus = _getNextActionStatus(item.itemStatus);

    if (item.itemStatus == ItemStatus.pending) {
      // إظهار خيارين: قبول أو رفض
      Get.defaultDialog(
        title: "معالجة المنتج",
        middleText: "هل تريد قبول هذا المنتج للبدء في تجهيزه؟",
        textConfirm: "قبول",
        textCancel: "رفض المنتج",
        confirmTextColor: Colors.white,
        onConfirm: () {
          Get.back();
          StoreOrderController.instance.changeStatus(
            order.storeId,
            order.mainOrderId,
            item.productId,
            ItemStatus.accepted,
          );
        },
        onCancel: () {
          // يمكنك إضافة منطق الرفض هنا
          StoreOrderController.instance.changeStatus(
            order.storeId,
            order.mainOrderId,
            item.productId,
            ItemStatus.rejected,
          );
        },
      );
    } else if (nextStatus != null) {
      // انتقال مباشر للحالة التالية (مثل من تجهيز إلى جاهز)
      StoreOrderController.instance.changeStatus(
        order.storeId,
        order.mainOrderId,
        item.productId,
        nextStatus,
      );
    }
  }
}

*/












/*
class OrderDetailScreen extends StatelessWidget {
  final StoreOrdersModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("تفاصيل طلب #${order.mainOrderId}")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "منتجات الطلب",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: TSizes.spaceBtwItems),

              // عرض قائمة المنتجات
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.items?.length ?? 0,
                itemBuilder: (_, index) {
                  final item = order.items![index];
                  return _buildItemCard(item, context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(CartItemModel item, BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: TSizes.md),
      child: Padding(
        padding: const EdgeInsets.all(TSizes.md),
        child: Row(
          children: [
            TRoundedImage(
              imageType: ImageType.network,
              image: item.image,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),

            const SizedBox(width: TSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title ?? "",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text("الكمية: ${item.quantity}"),
                  Text(
                    "الحالة: ${item.itemStatus}",
                    style: const TextStyle(color: TColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildMiniStep(
                        "جديد",
                        item.itemStatus == ItemStatus.pending,
                      ),
                      _buildDivider(
                        item.itemStatus == ItemStatus.accepted ||
                            item.itemStatus == ItemStatus.readyForPickup,
                      ),
                      _buildMiniStep(
                        "تجهيز",
                        item.itemStatus == ItemStatus.accepted,
                      ),
                      _buildDivider(
                        item.itemStatus == ItemStatus.readyForPickup,
                      ),
                      _buildMiniStep(
                        "جاهز",
                        item.itemStatus == ItemStatus.readyForPickup,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_note, color: TColors.primary),
              onPressed: () => _showStatusBottomSheet(item),
            ),
          ],
        ),
      ),
    );
  }

  // --- البوب اب لتغيير الحالة ---

  void _showStatusBottomSheet(CartItemModel item) {
    // منطق تحديد الخيارات المتاحة بناءً على الحالة الحالية
    Widget availableOptions;

    switch (item.itemStatus) {
      case ItemStatus.pending: // الحالة: جديد
        availableOptions = Column(
          children: [
            _statusOption(
              ItemStatus.accepted,
              "قبول وتجهيز الطلب",
              Colors.blue,
              item,
            ),
            _statusOption(
              ItemStatus.rejected,
              "رفض المنتج نهائياً",
              Colors.red,
              item,
            ),
          ],
        );
        break;

      case ItemStatus.accepted: // الحالة: قيد التجهيز
        availableOptions = _statusOption(
          ItemStatus.readyForPickup,
          "تأكيد الجاهزية للاستلام",
          Colors.orange,
          item,
        );
        break;

      case ItemStatus.readyForPickup: // الحالة: جاهز للاستلام
        availableOptions = const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text(
            "المنتج بانتظار استلام العميل/المندوب",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        );
        break;

      default:
        availableOptions = const Text("لا يمكن تعديل حالة هذا المنتج حالياً");
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // شريط السحب العلوي (تجميلي)
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "تحديث حالة المعالجة",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 10),
            availableOptions, // الخيارات المتغيرة
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /*
  void _showStatusBottomSheet(CartItemModel item) {
    Get.bottomSheet(
      // استخدام الـ Wrap لضمان أخذ مساحة المحتوى فقط
      Wrap(
        children: [
          Container(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            decoration: const BoxDecoration(
              color: Colors.white, // اللون داخل الـ Decoration
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "تحديث حالة المنتج",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                _statusOption(
                  ItemStatus.accepted,
                  "قبول وتجهيز",
                  Colors.blue,
                  item,
                ),
                _statusOption(
                  ItemStatus.readyForPickup,
                  "جاهز للاستلام",
                  Colors.orange,
                  item,
                ),
                _statusOption(
                  ItemStatus.rejected,
                  "رفض المنتج",
                  Colors.red,
                  item,
                ),
                const SizedBox(height: TSizes.md),
              ],
            ),
          ),
        ],
      ),
      isScrollControlled: true, // لضمان ظهور المحتوى بشكل كامل
      backgroundColor:
          Colors.transparent, // لجعل الحواف الدائرية تظهر بشكل جميل
    );
  }
*/

  Widget _statusOption(
    ItemStatus status,
    String title,
    Color color,
    CartItemModel item,
  ) {
    return ListTile(
      leading: Icon(Icons.circle, color: color, size: 12),
      title: Text(title),
      onTap: () {
        Get.back(); // إغلاق البوب اب
        StoreOrderController.instance.changeStatus(
          order.storeId,
          order.mainOrderId,
          item.productId,
          status,
        );
      },
    );
  }

  Widget _buildMiniStep(String label, bool isActive) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        color: isActive ? TColors.primary : Colors.grey,
        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildDivider(bool isActive) {
    return Container(
      width: 15,
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: isActive ? TColors.primary : Colors.grey[300],
    );
  }
}
*/