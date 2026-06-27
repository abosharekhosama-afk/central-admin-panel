import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/core/common/widgets/shimmers/driver_card_shimmer.dart';
import 'package:admin_store_app/features/driver/controller/driver_controller.dart';
import 'package:admin_store_app/features/driver/model/driver_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
// افتراض أنك تستورد TDelayedFadeIn والكونترولر من مساراتها الصحيحة

class DriversScreen extends StatelessWidget {
  DriversScreen({super.key});

  final controller = Get.put(DriverController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: TAppBar(
        title: const Text(
          "إدارة المناديب",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // 1. شريط الفلترة
          _buildModernFilterBar(),

          // 2. قائمة المناديب
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: 6,
                  itemBuilder: (_, __) => const TDriverCardShimmer(),
                );
              }

              if (controller.filteredDrivers.isEmpty) {
                return const Center(child: Text("لا يوجد مناديب بهذه الحالة"));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.filteredDrivers.length,
                itemBuilder: (_, index) {
                  final driver = controller.filteredDrivers[index];
                  // استخدام كلاس الأنيميشن الخاص بك
                  return TDelayedFadeIn(
                    delayInMilliseconds: 300 + (index * 100),
                    child: _buildDriverCard(context, driver),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// بناء شريط الفلترة
  Widget _buildFilterBar() {
    final filters = ['الكل', 'نشط', 'غير نشط'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Obx(
          () => Row(
            children: filters.map((filter) {
              final isSelected = controller.currentFilter.value == filter;
              return Padding(
                padding: const EdgeInsets.only(left: 12),
                child: ChoiceChip(
                  label: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: Colors.blueAccent,
                  backgroundColor: Colors.grey[100],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (_) => controller.filterDrivers(filter),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  /// بناء بطاقة المندوب
  /* Widget _buildDriverCard(BuildContext context, DriverModel driver) {
    return GestureDetector(
      onTap: () => _showDriverBottomSheet(context, driver),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          children: [
            // صورة المندوب
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.blue.withOpacity(0.1),
                  width: 2,
                ),
                image: DecorationImage(
                  image: NetworkImage(driver.profilePicture),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // البيانات الأساسية
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    driver.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Iconsax.call, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        driver.phoneNumber,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // حالة المندوب
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: driver.isActive
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                driver.isActive ? "نشط" : "غير نشط",
                style: TextStyle(
                  color: driver.isActive ? Colors.green : Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
*/
  /// البوتم شيت الاحترافي لعرض التفاصيل
  /*void _showDriverBottomSheet(BuildContext context, DriverModel driver) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // يأخذ مساحة المحتوى فقط
          children: [
            // مؤشر السحب العلوي
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),

            // الصورة البارزة
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TRoundedImage(
                imageType: ImageType.network,
                image: driver.profilePicture,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),

            // الاسم والحالة
            Text(
              driver.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  driver.isActive ? Iconsax.verify5 : Iconsax.close_circle,
                  color: driver.isActive ? Colors.green : Colors.red,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  driver.isActive ? "حساب نشط ومصرح" : "حساب متوقف مؤقتاً",
                  style: TextStyle(
                    color: driver.isActive ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // التفاصيل (بطاقات صغيرة)
            _buildDetailRow(Iconsax.sms, "البريد الإلكتروني", driver.email),
            const Divider(height: 30, color: Colors.black12),
            _buildDetailRow(Iconsax.call, "رقم الهاتف", driver.phoneNumber),
            const Divider(height: 30, color: Colors.black12),
            _buildDetailRow(
              Iconsax.calendar_1,
              "تاريخ الانضمام",
              driver.createdAt != null
                  ? driver.createdAt.toString().split(' ')[0]
                  : 'غير معروف',
            ),

            const SizedBox(height: 32),

            // زر إغلاق أو إجراء
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "إغلاق التفاصيل",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true, // مهم للسماح للبوتم شيت بأخذ مساحته براحة
      enterBottomSheetDuration: const Duration(milliseconds: 300),
      exitBottomSheetDuration: const Duration(milliseconds: 300),
    );
  }
*/
  /// عنصر بناء الصفوف داخل البوتم شيت
  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.blue, size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ],
    );
  }

  ////////////////////
  ///

  /// شريط الفلترة الحديث (ياخذ كامل المساحة)
  Widget _buildModernFilterBar() {
    final filters = ['الكل', 'نشط', 'غير نشط'];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Obx(
        () => Row(
          children: filters.map((filter) {
            final isSelected = controller.currentFilter.value == filter;
            return Expanded(
              child: GestureDetector(
                onTap: () => controller.filterDrivers(filter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blueAccent : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[600],
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// بطاقة المندوب بتصميم "Glassmorphism" خفيف
  Widget _buildDriverCard(BuildContext context, DriverModel driver) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        onTap: () => _showDriverBottomSheet(context, driver),
        leading: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            image: DecorationImage(
              image: NetworkImage(driver.profilePicture),
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(
          driver.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            driver.phoneNumber,
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: driver.isActive
                ? const Color(0xFFE8F5E9)
                : const Color(0xFFFFEBEE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            driver.isActive ? "نشط" : "متوقف",
            style: TextStyle(
              color: driver.isActive ? Colors.green[700] : Colors.red[700],
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  /// البوتم شيت المطور مع خيار تغيير الحالة
  void _showDriverBottomSheet(BuildContext context, DriverModel driver) {
    // متغير محلي لمتابعة التبديل داخل الشيت
    RxBool tempStatus = driver.isActive.obs;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 25),

              // قسم الحالة (التغيير السريع)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[100]!),
                ),
                child: Row(
                  children: [
                    const Icon(Iconsax.shield_tick, color: Colors.blueAccent),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "حالة الحساب",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Obx(
                      () => Switch(
                        value: tempStatus.value,
                        activeColor: Colors.green,
                        onChanged: (val) async {
                          // 1. تحديث الحالة في الواجهة فوراً (UI)
                          tempStatus.value = val;

                          // 2. استدعاء الكنترولر لتحديث Firebase
                          await controller.changeDriverStatus(driver, val);

                          // ملاحظة: إذا فشلت العملية، السنابار سيخبر المستخدم بالخطأ
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // معلومات المندوب
              _buildInfoTile(Iconsax.user, "الاسم الكامل", driver.name),
              _buildInfoTile(Iconsax.sms, "البريد الإلكتروني", driver.email),
              _buildInfoTile(Iconsax.call, "رقم الجوال", driver.phoneNumber),

              const SizedBox(height: 30),

              // أزرار الإجراءات
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: BorderSide(color: Colors.grey[200]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "إلغاء",
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // تنفيذ الحفظ النهائي إذا أردت
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "حفظ التغييرات",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[400]),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
