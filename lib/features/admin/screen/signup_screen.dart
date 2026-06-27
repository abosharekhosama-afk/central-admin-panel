import 'package:admin_store_app/core/common/widgets/layouts/templates/login_template.dart';
import 'package:admin_store_app/core/common/widgets/login_signup/form_divider.dart';
import 'package:admin_store_app/features/admin/controller/signup_controller.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:admin_store_app/utils/validators/validation.dart'; // افترض وجود كلاس للفاليديتور

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SignupController());

    return Scaffold(
      body: TLoginTemplate(
        child: Form(
          key: controller.signupFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان
              Text(
                "إنشاء حساب مدير جديد",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),

              // الاسم الأول والاسم الأخير (Row)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller.firstName,
                      validator: (value) =>
                          TValidator.validateEmptyText('الاسم الأول', value),
                      decoration: const InputDecoration(
                        labelText: 'الاسم الأول',
                        prefixIcon: Icon(Iconsax.user),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: controller.lastName,
                      validator: (value) =>
                          TValidator.validateEmptyText('الاسم الأخير', value),
                      decoration: const InputDecoration(
                        labelText: 'الاسم الأخير',
                        prefixIcon: Icon(Iconsax.user),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // البريد الإلكتروني
              TextFormField(
                controller: controller.email,
                validator: (value) => TValidator.validateEmail(value),
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Iconsax.direct),
                ),
              ),
              const SizedBox(height: 16),

              // رقم الهاتف
              TextFormField(
                controller: controller.phoneNumber,
                validator: (value) => TValidator.validatePhoneNumber(value),
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  prefixIcon: Icon(Iconsax.call),
                ),
              ),
              const SizedBox(height: 16),

              // كلمة المرور مع خاصية الإخفاء والإظهار
              Obx(
                () => TextFormField(
                  controller: controller.password,
                  obscureText: controller.hidePassword.value,
                  validator: (value) => TValidator.validatePassword(value),
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور',
                    prefixIcon: const Icon(Iconsax.password_check),
                    suffixIcon: IconButton(
                      onPressed: () => controller.hidePassword.value =
                          !controller.hidePassword.value,
                      icon: Icon(
                        controller.hidePassword.value
                            ? Iconsax.eye_slash
                            : Iconsax.eye,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // زر إنشاء الحساب
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? () {}
                        : () => controller.signup(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("إنشاء الحساب والبدء"),
                  ),
                ),
              ),
              TFormDivider(dividerText: "أو سجل عبر"),
              TextButton(
                onPressed: () => Get.toNamed(TRoutes.login),
                child: Text("ليس لديك حساب"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
