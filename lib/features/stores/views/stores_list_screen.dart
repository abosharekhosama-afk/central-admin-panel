import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/core/common/widgets/shimmers/store_card_shimmer.dart';
import 'package:admin_store_app/features/stores/controllers/store_controller.dart';
import 'package:admin_store_app/features/stores/models/user_stor_model.dart';
import 'package:admin_store_app/features/stores/views/store_detail_screen.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:iconsax/iconsax.dart';

class StoresListScreen extends StatelessWidget {
  const StoresListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StoreController());

    return Scaffold(
      backgroundColor: TColors.primaryBackground,
      appBar: TAppBar(
        title: const Text(
          "المتاجر والشركاء",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          /// 1. شريط الفلترة المطور
          _buildFilterBar(controller),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: 6,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (_, __) => const TStoreCardShimmer(),
                );
              }
              if (controller.filteredStores.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.filteredStores.length,
                itemBuilder: (_, index) {
                  final store = controller.filteredStores[index];
                  return TDelayedFadeIn(
                    delayInMilliseconds:
                        300 + (index * 100), // نفس منطق التأخير الخاص بك
                    // تأخير تصاعدي لكل عنصر
                    child: _buildStoreCard(context, store),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// 2. تصميم بطاقة المتجر العصرية
  Widget _buildStoreCard(BuildContext context, StoreModel store) {
    return GestureDetector(
      onTap: () => Get.to(() => StoreDetailScreen(storeFromList: store)),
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
            // صورة المتجر مع تأثير ظل خفيف
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: TColors.primary.withOpacity(0.1),
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                backgroundImage: NetworkImage(store.profilePicture),
                radius: 35,
              ),
            ),
            const SizedBox(width: 15),

            // معلومات المتجر
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        store.storName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      _buildStatusBadge(store.storeStatus),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Iconsax.location,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${store.addressModel.city}, ${store.addressModel.country}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // إحصائية بسيطة تحت الاسم
                  Row(
                    children: [
                      _buildMiniStat(
                        Iconsax.percentage_circle,
                        "${store.commissionRate}%",
                      ),
                      const SizedBox(width: 12),
                      _buildMiniStat(Iconsax.star1, "${store.rating}"),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Iconsax.arrow_left_2, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  /// ودجت لإظهار إحصائية صغيرة داخل البطاقة
  Widget _buildMiniStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: TColors.primary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /// 3. بادج الحالة بتصميم Soft Pastel
  Widget _buildStatusBadge(StoreStatus status) {
    Color color;
    String text;

    switch (status) {
      case StoreStatus.active:
        color = Colors.green;
        text = "نشط";
        break;
      case StoreStatus.suspended:
        color = Colors.red;
        text = "محظور";
        break;
      case StoreStatus.pending:
        color = Colors.orange;
        text = "معلق";
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }

  /// 4. شريط الفلترة المطور (تنسيق أفقي نظيف)
  Widget _buildFilterBar(StoreController controller) {
    final List<Map<String, dynamic>> filterOptions = [
      {'label': 'الكل', 'status': 'الكل'},
      {'label': 'النشطة', 'status': StoreStatus.active.name},
      {'label': 'بانتظار المراجعة', 'status': StoreStatus.pending.name},
      {'label': 'المحظورة', 'status': StoreStatus.suspended.name},
    ];

    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filterOptions.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final option = filterOptions[index];
          return Obx(() {
            final isSelected =
                controller.selectedStatus.value == option['status'];
            return GestureDetector(
              onTap: () => controller.filterStores(option['status']),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(left: 10),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? TColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isSelected ? TColors.primary : Colors.grey.shade200,
                  ),
                ),
                child: Text(
                  option['label'],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  /// شاشة فارغة بتصميم جذاب
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.shop_remove, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            "لا يوجد متاجر حالياً",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }
}




/*
class StoresListScreen extends StatelessWidget {
  const StoresListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StoreController());

    return Scaffold(
      appBar: AppBar(title: const Text("إدارة المتاجر والشركاء")),
      body: Column(
        children: [
          // شريط الفلترة
          _buildFilterBar(controller),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.filteredStores.isEmpty) {
                return const Center(
                  child: Text("لا توجد متاجر تطابق هذا الفلتر"),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.filteredStores.length,
                itemBuilder: (_, index) {
                  final store = controller.filteredStores[index];
                  return _buildStoreCard(store);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreCard(StoreModel store) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        onTap: () => Get.to(() => StoreDetailScreen(store: store)),
        leading: CircleAvatar(
          backgroundImage: NetworkImage(store.profilePicture),
          radius: 30,
        ),
        title: Text(
          store.storName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${store.addressModel.city}, ${store.addressModel.country}"),
            Text(
              "انضم في: ${DateFormat('yyyy-MM-dd').format(store.createdAt ?? DateTime.now())}",
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: _buildStatusBadge(store.storeStatus),
      ),
    );
  }

  Widget _buildStatusBadge(StoreStatus status) {
    Color color = status == StoreStatus.active ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.name,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildFilterBar(StoreController controller) {
    // قائمة الحالات المستخرجة من الـ Enum الخاص بك + خيار "الكل"
    final statuses = ["الكل", ...StoreStatus.values.map((e) => e.name)];

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final status = statuses[index];
          return Obx(() {
            final isSelected = controller.selectedStatus.value == status;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  label: Text(status),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      controller.filterStores(status);
                    }
                  },
                  // تنسيق حديث للـ Chip
                  selectedColor: const Color(0xFF4B68FF),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  backgroundColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected
                          ? Colors.transparent
                          : Colors.grey.shade300,
                    ),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
*/