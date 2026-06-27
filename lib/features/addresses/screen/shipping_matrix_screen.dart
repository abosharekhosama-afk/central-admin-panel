import 'package:admin_store_app/core/common/widgets/shimmers/shipping_matrix_shimmer.dart';
import 'package:admin_store_app/features/addresses/controller/admin_shipping_matrix_controller.dart';
import 'package:admin_store_app/features/addresses/model/Shipping_Rate_Matrix_Model.dart';
import 'package:admin_store_app/features/addresses/model/shipping_rate_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShippingMatrixScreen extends StatelessWidget {
  const ShippingMatrixScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminShippingMatrixController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'مصفوفة تكاليف الشحن المتعددة',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // 🔍 حقل البحث العصري
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: controller.searchController,
              onChanged: (value) => controller.searchRates(value),
              decoration: InputDecoration(
                hintText: 'البحث باسم منطقة البداية (مثال: الجلاء)...',
                prefixIcon: const Icon(Icons.search, color: Colors.orange),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
          ),

          // 📜 القائمة مع التمرير اللانهائي والشيمر
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const ShippingMatrixShimmer();
              }

              if (controller.matrixRates.isEmpty) {
                return const Center(
                  child: Text("لا توجد مصفوفات شحن مسجلة حالياً"),
                );
              }

              return ListView.builder(
                controller: controller.scrollController,
                itemCount:
                    controller.matrixRates.length +
                    (controller.isMoreLoading.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index < controller.matrixRates.length) {
                    final rate = controller.matrixRates[index];
                    return _buildModernRateCard(context, rate, controller);
                  } else {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.orange),
                      ),
                    );
                  }
                },
              );
            }),
          ),
        ],
      ),

      // ➕ زر الإضافة العائم لإطلاق الديلوج
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
        label: const Text(
          "إضافة تسعيرة",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () => _showShippingFormDialog(context, null),
      ),
    );
  }

  // ✨ تصميم البطاقة الحديثة والمفصلة (Card)
  Widget _buildModernRateCard(
    BuildContext context,
    ShippingRateMatrixModel rate,
    AdminShippingMatrixController controller,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // أيقونة الرحلة التوضيحية
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: TColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: TColors.secondary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),

          // تفاصيل المسار (من -> إلى)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.storefront, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      "من: ${rate.fromCity} (${rate.fromGovernorate})",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 6.0, top: 2, bottom: 2),
                  child: Icon(
                    Icons.arrow_downward,
                    size: 14,
                    color: Colors.orange,
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.person_pin_circle_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "إلى: ${rate.toCity} (${rate.toGovernorate})",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // السعر والعمليات التعديلية
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "₪${rate.deliveryFee}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: Colors.blue,
                      size: 20,
                    ),
                    onPressed: () => _showShippingFormDialog(context, rate),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                      size: 20,
                    ),
                    onPressed: () =>
                        _showDeleteConfirmation(context, rate.id, controller),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 💬 الديلوج الحديث للإدخال والتعديل المتكامل مع القوائم المنسدلة
  void _showShippingFormDialog(
    BuildContext context,
    ShippingRateMatrixModel? rate,
  ) {
    final controller = AdminShippingMatrixController.instance;
    final isEdit = rate != null;

    if (isEdit) {
      controller.feeController.text = rate.deliveryFee.toString();
    } else {
      controller.clearInputs();
    }

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.95,
          constraints: const BoxConstraints(maxWidth: 450),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? "تعديل تكلفة التوصيل" : "إضافة مسار شحن جديد",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(height: 24),

                // إذا كنا في حالة إضافة، تظهر القوائم المنسدلة لاختيار العناوين المستندة لكوليكشن الشحن الحالي
                if (!isEdit) ...[
                  const Text(
                    "موقع المتجر (نقطة الانطلاق)",
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => DropdownButtonFormField<ShippingRateModel>(
                      hint: const Text("اختر منطقة المتجر"),
                      items: controller.availableAddresses.map((addr) {
                        return DropdownMenuItem<ShippingRateModel>(
                          value: addr,
                          child: Text(
                            "${addr.city} - ${addr.governorate} - ${addr.street}",
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => controller.selectedFromAddress = val,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "موقع الزبون (نقطة الوصول)",
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => DropdownButtonFormField<ShippingRateModel>(
                      hint: const Text("اختر منطقة الزبون"),
                      items: controller.availableAddresses.map((addr) {
                        return DropdownMenuItem<ShippingRateModel>(
                          value: addr,
                          child: Text(
                            "${addr.city} - ${addr.governorate} - ${addr.street}",
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => controller.selectedToAddress = val,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // في حالة التعديل، نعرض نصاً ثابتاً للمناطق منعاً لتخريب المعرف الموحد
                  Text(
                    "المسار: من ${rate.fromCity} إلى ${rate.toCity}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                const SizedBox(height: 16),
                const Text(
                  "تكلفة التوصيل (بالشيكل ₪)",
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.feeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "مثال: 5.0",
                    prefixIcon: const Icon(
                      Icons.monetization_on_outlined,
                      color: Colors.orange,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // الأزرار التفاعلية للمودال
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Get.back(),
                        child: const Text(
                          "إلغاء",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () => controller.submitShippingRate(
                          existingId: isEdit ? rate.id : null,
                        ),
                        child: Text(
                          isEdit ? "تحديث" : "حفظ",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // نافذة تأكيد الحذف
  void _showDeleteConfirmation(
    BuildContext context,
    String id,
    AdminShippingMatrixController controller,
  ) {
    Get.defaultDialog(
      title: "تأكيد الحذف",
      middleText:
          "هل أنت متأكد من رغبتك في حذف تسعيرة الشحن لهذا المسار الجغرافي؟",
      textConfirm: "نعم، احذف",
      textCancel: "تراجع",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        controller.removeRate(id);
        Get.back();
      },
    );
  }
}
