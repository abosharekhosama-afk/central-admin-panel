import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:admin_store_app/features/admin/controller/profile_controller.dart';
import 'package:admin_store_app/features/admin/model/admin_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AdminProfileController.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD), // لون خلفية هادئ جداً
      body: Obx(() {
        if (controller.admin.value == null)
          return const Center(child: CircularProgressIndicator());

        final adminData = controller.admin.value!;

        return SingleChildScrollView(
          child: Column(
            children: [
              // --- Header الجزء العلوي مع الصورة ---
              Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [TColors.primary, (TColors.secondary)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(50),
                        bottomRight: Radius.circular(50),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 130,
                    child: _buildProfileImage(controller, adminData),
                  ),
                  // زر الرجوع
                  Positioned(
                    top: 50,
                    right: 20,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_right, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 80),

              // --- اسم المسؤول ---
              Text(
                "${adminData.firstName} ${adminData.lastName}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                adminData.role.toUpperCase(),
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 30),

              // --- الحقول (عرض أو تعديل) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: controller.isEditing.value
                      ? _buildEditMode(controller)
                      : _buildViewMode(adminData),
                ),
              ),
            ],
          ),
        );
      }),
      // --- الزر العائم الحديث للتعديل ---
      floatingActionButton: Obx(
        () => FloatingActionButton.extended(
          onPressed: () => controller.toggleEditing(),
          backgroundColor: controller.isEditing.value
              ? Colors.green
              : TColors.primary,
          label: Text(
            controller.isEditing.value ? "حفظ التغييرات" : "تعديل البروفايل",
          ),
          icon: Icon(controller.isEditing.value ? Icons.check : Icons.edit),
        ),
      ),
    );
  }

  // ويدجت الصورة مع أيقونة الرفع

  // في ملف admin_profile_screen.dart

  Widget _buildProfileImage(
    AdminProfileController controller,
    AdminModel adminData,
  ) {
    return Stack(
      children: [
        // استخدام Hero هنا للانتقال السلس بين الشاشات إذا لزم الأمر
        Hero(
          tag: 'profile_pic',
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 65,
              backgroundColor: Colors.white,
              // استخدام CachedNetworkImage أفضل للسرعة
              backgroundImage: adminData.profilePicture.isNotEmpty
                  ? NetworkImage(adminData.profilePicture)
                  : null,
              child: adminData.profilePicture.isEmpty
                  ? const Icon(Icons.person, size: 60, color: Colors.grey)
                  : null,
            ),
          ),
        ),

        // زر الكاميرا يظهر فقط في وضع التعديل (أو دائماً حسب رغبتك)
        Obx(
          () => AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: controller.isEditing.value ? 1.0 : 0.0,
            child: Positioned(
              bottom: 5,
              right: 5,
              child: GestureDetector(
                onTap: controller.isEditing.value
                    ? () => controller.uploadProfilePicture()
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /* Widget _buildProfileImage(
    AdminProfileController controller,
    AdminModel adminData,
  ) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey[200],
            backgroundImage: adminData.profilePicture.isNotEmpty
                ? NetworkImage(adminData.profilePicture)
                : null,
            child: adminData.profilePicture.isEmpty
                ? const Icon(Icons.person, size: 50)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => controller.uploadProfilePicture(),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.blue,
                child: Icon(Icons.camera_alt, size: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
*/
  // وضع العرض
  Widget _buildViewMode(AdminModel data) {
    return Column(
      key: const ValueKey(1),
      children: [
        _infoTile("البريد الإلكتروني", data.email, Icons.email_outlined),
        _infoTile("رقم الهاتف", data.phoneNumber, Icons.phone_android_outlined),
      ],
    );
  }

  // وضع التعديل (يظهر حقول الاسم)
  Widget _buildEditMode(AdminProfileController controller) {
    return Form(
      key: controller.profileFormKey, // ✅ استخدم المرجع الثابت من الكنترولر
      child: Column(
        key: const ValueKey(2),
        children: [
          TDelayedFadeIn(
            // تأثير من مكتبة animate_do أو يمكنك استخدام AnimatedSwitcher
            delayInMilliseconds: 300 + (100),
            child: Column(
              children: [
                _buildModernTextField(
                  controller: controller.firstNameController,
                  label: "الاسم الأول",
                  icon: Iconsax.user,
                ),
                const SizedBox(height: 16),
                _buildModernTextField(
                  controller: controller.lastNameController,
                  label: "الاسم الأخير",
                  icon: Iconsax.user_edit,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 14, color: Colors.orange),
              SizedBox(width: 5),
              Text(
                "يمكنك تعديل الاسم والصورة حالياً",
                style: TextStyle(color: Colors.orange, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ويدجت مساعد للحقول بتصميم عصري
  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: TColors.primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: TColors.primary),
        ),
      ),
    );
  }

  /*Widget _buildEditMode(AdminProfileController controller) {
    return Column(
      key: const ValueKey(2),
      children: [
        TextField(
          controller: controller.firstNameController,
          decoration: InputDecoration(
            labelText: "الاسم الأول",
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
        const SizedBox(height: 15),
        TextField(
          controller: controller.lastNameController,
          decoration: InputDecoration(
            labelText: "الاسم الأخير",
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "ملاحظة: يمكنك تعديل الاسم فقط حالياً",
          style: TextStyle(color: Colors.orange, fontSize: 12),
        ),
      ],
    );
  }
*/
  Widget _infoTile(String title, String subtitle, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: TColors.primary),
        title: Text(
          title,
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
