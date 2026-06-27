import 'package:admin_store_app/features/users/controllers/AllUsersController.dart';
import 'package:admin_store_app/features/users/views/UserCard.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AllUsersScreen extends StatelessWidget {
  const AllUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AllUsersController());

    return Scaffold(
      backgroundColor: TColors.primaryBackground,
      appBar: AppBar(title: const Text("إدارة المستخدمين")),
      body: Column(
        children: [
          // 1. حقل البحث
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextFormField(
              controller: controller.searchController,

              // 1. تفعيل البحث عند الضغط على "تم" من لوحة المفاتيح
              onFieldSubmitted: (value) => controller.searchUsers(),

              // 2. تغيير نوع زر لوحة المفاتيح إلى "بحث" بدلاً من "إدخال"
              textInputAction: TextInputAction.search,

              decoration: InputDecoration(
                prefixIcon: const Icon(Iconsax.search_normal),
                hintText: "ابحث بالاسم أو الرقم...",

                // 3. إضافة زر بحث أيقوني في نهاية الحقل
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (controller.searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Iconsax.close_circle),
                        onPressed: () {
                          controller.searchController.clear();
                          controller.fetchInitialUsers();
                        },
                      ),
                    IconButton(
                      icon: const Icon(
                        Iconsax.arrow_right_3,
                        color: TColors.primary,
                      ),
                      onPressed: () => controller.searchUsers(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /*Padding(
            padding: const EdgeInsets.all(16),
            child: TextFormField(
              controller: controller.searchController,
              onChanged: (val) => controller.search(val),
              decoration: InputDecoration(
                prefixIcon: const Icon(Iconsax.search_normal),
                hintText: "ابحث بالاسم أو الرقم...",
                suffixIcon: IconButton(
                  icon: const Icon(Iconsax.close_circle),
                  onPressed: () => controller.searchController.clear(),
                ),
              ),
            ),
          ),*/

          // 2. قائمة المستخدمين
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value)
                return const Center(child: CircularProgressIndicator());
              if (controller.allUsers.isEmpty)
                return const Center(child: Text("لا يوجد مستخدمين"));

              return ListView.builder(
                controller: controller.scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount:
                    controller.allUsers.length +
                    (controller.isMoreLoading.value ? 1 : 0),
                itemBuilder: (_, index) {
                  if (index < controller.allUsers.length) {
                    final user = controller.allUsers[index];
                    return UserCard(user: user);
                  } else {
                    return const Padding(
                      padding: EdgeInsets.all(10),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
