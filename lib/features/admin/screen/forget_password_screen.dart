import 'package:admin_store_app/core/common/widgets/layouts/templates/login_template.dart';
import 'package:admin_store_app/features/admin/controller/forget_password_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:admin_store_app/utils/validators/validation.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ForgetPasswordController());

    return Scaffold(
      appBar: AppBar(), // زر الرجوع التلقائي
      body: TLoginTemplate(
        child: Form(
          key: controller.forgetPasswordFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // أيقونة توضيحية
              const Center(
                child: Icon(
                  Iconsax.password_check,
                  size: 80,
                  color: Color(0xFF4B68FF),
                ),
              ),
              const SizedBox(height: 32),

              // العناوين
              Text(
                "نسيت كلمة المرور؟",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Text(
                "لا تقلق، أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور الخاصة بك.",
                style: Theme.of(context).textTheme.labelMedium,
              ),

              const SizedBox(height: 32),

              // حقل البريد الإلكتروني
              TextFormField(
                controller: controller.email,
                validator: TValidator.validateEmail,
                decoration: const InputDecoration(
                  labelText: "البريد الإلكتروني",
                  prefixIcon: Icon(Iconsax.direct_right),
                ),
              ),

              const SizedBox(height: 32),

              // زر الإرسال
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.sendPasswordResetEmail(),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("إرسال الرابط"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
