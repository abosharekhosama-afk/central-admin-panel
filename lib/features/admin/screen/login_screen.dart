import 'package:admin_store_app/core/common/widgets/layouts/templates/login_template.dart';
import 'package:admin_store_app/core/common/widgets/login_signup/form_divider.dart';
import 'package:admin_store_app/features/admin/controller/login_controller.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());

    return Scaffold(
      body: TLoginTemplate(
        child: Form(
          key: controller.loginFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الرأس (الشعار والترحيب)
              Text(
                "مرحباً بك أسامة 👋",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: TSizes.sm),
              Text(
                "قم بتسجيل الدخول لإدارة متجرك",
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: TSizes.spaceBtwSections),

              // حقول الإدخال بتصميم عصري
              TextFormField(
                controller: controller.email,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Iconsax.direct),
                  labelText: "البريد الإلكتروني",
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              TextFormField(
                controller: controller.password,
                obscureText: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Iconsax.password_check),
                  labelText: "كلمة المرور",
                  suffixIcon: Icon(Iconsax.eye_slash),
                ),
              ),

              const SizedBox(height: TSizes.spaceBtwSections),

              // زر الدخول بتأثير بصري
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? () {}
                        : () => controller.login(),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator()
                        : const Text("دخول للنظام"),
                  ),
                ),
              ),

              TFormDivider(dividerText: "أو سجل عبر"),
              TextButton(
                onPressed: () => Get.toNamed(TRoutes.register),
                child: Text("ليس لديك حساب"),
              ),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      "أو سجل عبر",
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 16),

              // زر جوجل
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: () {},
                  icon: const Image(
                    width: 24,
                    height: 24,
                    image: AssetImage(
                      TImages.google,
                    ), // تأكد من وجود أيقونة جوجل في ملف الصور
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
