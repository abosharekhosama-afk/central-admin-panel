import 'package:admin_store_app/core/common/widgets/layouts/templates/login_template.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = Get.arguments ?? '';
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: TLoginTemplate(
        child: Column(
          children: [
            const Icon(Iconsax.verify, size: 100, color: Colors.green),
            const SizedBox(height: 32),
            Text(
              "تم إرسال بريد إعادة التعيين",
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              email,
              style: Theme.of(context).textTheme.labelLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              "أمانك هو أولويتنا! لقد أرسلنا لك رابطاً آمناً لتغيير كلمة المرور الخاصة بك وحماية حسابك.",
              style: Theme.of(context).textTheme.labelMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.offAllNamed(TRoutes.login),
                child: const Text("تم"),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {},
              child: const Text("إعادة إرسال الرابط"),
            ),
          ],
        ),
      ),
    );
  }
}
