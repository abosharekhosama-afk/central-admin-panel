import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/features/notification/controller/notification_admin_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class NotificationAdminScreen extends StatelessWidget {
  const NotificationAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationAdminController());

    return Scaffold(
      appBar: TAppBar(title: const Text("مركز الإشعارات الذكي")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "أرسل تنبيهاً فورياً لجمهورك",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // كرت اختيار الجمهور
            _buildSectionCard(
              title: "تحديد الجمهور المستهدف",
              child: Obx(
                () => Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: controller.selectedTarget.value,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Iconsax.user_tick),
                        border: OutlineInputBorder(),
                      ),
                      items: controller.targetOptions.entries.map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          controller.selectedTarget.value = val!,
                    ),
                    if (controller.selectedTarget.value ==
                        'specific_store') ...[
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: controller.storeIdController,
                        decoration: const InputDecoration(
                          labelText: "أدخل ID المتجر المستهدف",
                          prefixIcon: Icon(Iconsax.code),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // كرت محتوى الإشعار
            _buildSectionCard(
              title: "محتوى الإشعار",
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.titleController,
                    decoration: const InputDecoration(
                      labelText: "عنوان الإشعار",
                      prefixIcon: Icon(Iconsax.notification_status),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: controller.bodyController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: "نص الرسالة",
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 60),
                        child: Icon(Iconsax.edit),
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // زر الإرسال
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : () => controller.sendNotification(),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: controller.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "إرسال الإشعار الآن",
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت مساعدة لتنظيم الشكل
  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }
}
