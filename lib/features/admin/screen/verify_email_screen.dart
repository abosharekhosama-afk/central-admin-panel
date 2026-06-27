import 'package:admin_store_app/core/common/widgets/layouts/templates/login_template.dart';
import 'package:admin_store_app/features/admin/controller/verify_email_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:admin_store_app/data/repositories/authentication_repository.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/constants/text_strings.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    // حقن الكنترولر لبدء العمليات التلقائية
    final controller = Get.put(VerifyEmailController());

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => AuthenticationRepository.instance.logout(),
            icon: const Icon(CupertinoIcons.clear),
          ),
        ],
      ),
      body: TLoginTemplate(
        // استخدام القالب الموحد للأدمن
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // صورة توضيحية احترافية
            const Icon(
              Iconsax.message_tick,
              size: 100,
              color: Color(0xFF4B68FF),
            ),

            const SizedBox(height: TSizes.spaceBtwSections),

            Text(
              TTexts.confirmEmail,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: TSizes.spaceBtwItems),

            // عرض إيميل المستخدم المسجل
            Text(
              email ?? "admin@example.com",
              style: Theme.of(context).textTheme.labelLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: TSizes.spaceBtwItems),

            Text(
              TTexts.confirmEmailSubTitle,
              style: Theme.of(context).textTheme.labelMedium,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: TSizes.spaceBtwSections),

            // الأزرار
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => controller.checkEmailVerificationStatus(),
                child: const Text("تم التحقق، استمرار"),
              ),
            ),

            const SizedBox(height: TSizes.spaceBtwItems),

            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => controller.sendEmailVerification(),
                child: const Text("إعادة إرسال البريد"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
