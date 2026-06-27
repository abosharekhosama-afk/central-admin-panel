import 'package:admin_store_app/features/Refund/controller/RefundController.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class RefundCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const RefundCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final controller = RefundController.instance;
    bool isCompleted = data['status'] == 'completed';

    return GestureDetector(
      onTap: () => _showDetailsBottomSheet(
        context,
        data,
        controller,
      ), // عرض التفاصيل في BottomSheet بدلاً من التوسيع
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24), // حواف دائرية أكثر حداثة
          boxShadow: [
            BoxShadow(
              color: TColors.primary.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // لمسة لونية جانبية للحالة
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 6,
                  color: isCompleted ? TColors.success : TColors.warning,
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // أيقونة دائرية ناعمة
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                (isCompleted
                                        ? TColors.success
                                        : TColors.warning)
                                    .withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isCompleted ? Iconsax.tick_circle : Iconsax.timer_1,
                            color: isCompleted
                                ? TColors.success
                                : TColors.warning,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),

                        // معلومات الطلب
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "طلب رقم #${data['orderId']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                data['userName'],
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // المبلغ بتصميم مميز
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "${data['amountToRefund']}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: TColors.black,
                              ),
                            ),
                            const Text(
                              "₪",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(height: 1, thickness: 0.5),
                    const SizedBox(height: 12),

                    // شريط سفلي للمعلومات السريعة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildQuickInfo(
                          Iconsax.shop,
                          data['bankType'] ?? "بنك غير محدد",
                        ),
                        Icon(
                          Iconsax.arrow_right_3,
                          size: 18,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade500),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
      ],
    );
  }

  // دالة لعرض التفاصيل في BottomSheet "مودرن" بدلاً من الـ Expansion
  void _showDetailsBottomSheet(
    BuildContext context,
    Map<String, dynamic> data,
    RefundController controller,
  ) {
    bool isCompleted = data['status'] == 'completed';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "تفاصيل عملية الاسترداد",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            _buildDetailRow("المنتج", data['productName'], Iconsax.box),
            _buildDetailRow("رقم الهاتف", data['userPhone'], Iconsax.call),
            _buildDetailRow(
              "اسم البنك",
              data['bankType'] ?? "N/A",
              Iconsax.bank,
            ),
            _buildDetailRow(
              "رقم الحساب",
              data['bankAccount'] ?? "N/A",
              Iconsax.card,
            ),

            const SizedBox(height: 32),
            if (!isCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back();
                    controller.showConfirmRefundDialog(context, data);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        TColors.black, // أسود فخم بدلاً من ألوان مكررة
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "تأكيد وإرسال الحوالة الآن",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: TColors.primary),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: TColors.textSecondary)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

/*
class RefundCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const RefundCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final controller = RefundController.instance;
    bool isCompleted = data['status'] == 'completed';

    return Container(
      margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
      decoration: BoxDecoration(
        color: TColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? TColors.success.withOpacity(0.3)
              : TColors.borderPrimary,
        ),
        boxShadow: [
          BoxShadow(
            color: TColors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // الرأس: معلومات أساسية
        title: Row(
          children: [
            Text(
              "#${data['orderId']}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              "${data['amountToRefund']} ₪",
              style: TextStyle(
                color: TColors.success,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        subtitle: Text(data['userName'], style: const TextStyle(fontSize: 13)),
        leading: Icon(
          isCompleted ? Iconsax.tick_circle5 : Iconsax.timer_1,
          color: isCompleted ? TColors.success : TColors.warning,
        ),
        // التفاصيل التي تظهر عند النقر
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow("اسم المنتج:", data['productName']),
                _buildDetailRow("رقم الهاتف:", data['userPhone']),
                _buildDetailRow("البنك:", data['bankType'] ?? "غير محدد"),
                _buildDetailRow("رقم الحساب:", data['bankAccount'] ?? "N/A"),
                const SizedBox(height: 16),

                if (!isCompleted)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          controller.showConfirmRefundDialog(context, data),
                      icon: const Icon(Iconsax.wallet_money),
                      label: const Text("تأكيد التحويل البنكي"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TColors.secondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: TColors.textSecondary, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
*/
/*
class RefundOrderCard extends StatelessWidget {
  const RefundOrderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: TColors.white,
        borderRadius: BorderRadius.circular(TSizes.cardRadiusLg),
        boxShadow: [
          BoxShadow(
            color: TColors.softGrey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: TColors.borderPrimary.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          // رأس البطاقة: رقم الطلب والحالة
          Padding(
            padding: const EdgeInsets.all(TSizes.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Iconsax.box, size: 20, color: TColors.secondary),
                    const SizedBox(width: 8),
                    Text(
                      "#ORD-2026-992",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: TColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "مرفوض من المتجر",
                    style: TextStyle(color: TColors.error, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 0, color: TColors.borderLight),

          // تفاصيل العنوان والتاريخ
          ListTile(
            leading: const Icon(Iconsax.user_tag, color: TColors.primary),
            title: const Text("أسامة أحمد"),
            subtitle: const Text("059xxxxxxx | غزة، الرمال"),
            trailing: Text(
              "12/05/2026",
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),

          // فوتر البطاقة: المبلغ وزر الإجراء
          Container(
            padding: const EdgeInsets.all(TSizes.md),
            decoration: const BoxDecoration(
              color: TColors.cornsilk,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "المبلغ المطلوب استرداده",
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      "\$145.50",
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: TColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => _showRefundBottomSheet(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TColors.secondary,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Iconsax.wallet_money, size: 18),
                      SizedBox(width: 5),
                      Text("إرسال المال"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRefundBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // لجعل الحواف والضبابية تظهر
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: TColors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: TColors.borderDark,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 25),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TSizes.defaultSpace,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "تأكيد عملية الاسترداد",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "يرجى التأكد من تحويل المبلغ للزبون قبل تأكيد العملية في النظام.",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 25),

                  // صندوق معلومات الزبون (تميز بصري)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: TColors.cornsilk,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "رقم المحفظة / الحساب:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "0592736410",
                          style: TextStyle(
                            color: TColors.primary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // حقل إدخال رقم العملية
                  const Text("رقم مرجع التحويل (Reference)"),
                  const SizedBox(height: 8),
                  TextFormField(
                    decoration: const InputDecoration(
                      hintText: "أدخل رقم العملية للتتبع...",
                    ),
                  ),

                  const SizedBox(height: 35),

                  // أزرار الأكشن
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // هنا تضع كود تحديث Firebase
                        Get.back();
                        TLoaders.successSnackBar(
                          title: "تم الاسترداد",
                          message: "تم تحديث حالة الطلب وإشعار الزبون.",
                        );
                      },
                      child: const Text("تأكيد إرسال الأموال"),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: const Text("إلغاء"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/
