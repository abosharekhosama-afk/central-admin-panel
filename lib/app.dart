import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:admin_store_app/data/repositories/authentication_repository.dart';
import 'package:admin_store_app/data/repositories/category_repository.dart';
import 'package:admin_store_app/features/admin/controller/profile_controller.dart';
import 'package:admin_store_app/features/orders/controllers/store_order_controller.dart';
import 'package:admin_store_app/features/stores/controllers/store_controller.dart';
import 'package:admin_store_app/routes/app_routes.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:admin_store_app/utils/constants/text_strings.dart';
import 'package:admin_store_app/utils/helpers/network_manager.dart';
import 'package:admin_store_app/utils/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      // --- إعدادات اللغة العربية والاتجاه ---
      locale: const Locale('ar', 'SA'), // تحديد اللغة الافتراضية كعربية
      fallbackLocale: const Locale('ar', 'SA'),

      supportedLocales: const [Locale('ar', 'SA')],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // أو يمكنك اختيار Transition.rightToLeftWithFade ليكون مشابهاً لتأثيراتك
      //defaultTransition: Transition.rightToLeftWithFade,

      // مدة الانتقال (400 إلى 500 ملي ثانية هي الأفضل للتطبيقات الحديثة)
      //transitionDuration: const Duration(milliseconds: 400),

      // منحنى الحركة (يجعل البداية والنهاية ناعمة)
      customTransition: null, // إذا كنت لا تستخدم أنميشن مخصص جداً
      title: TTexts.appName,
      // themeMode: ThemeMode.system,
      showSemanticsDebugger: false,
      theme: TAppTheme.lightTheme,
      darkTheme: TAppTheme.darkTheme,
      initialRoute:
          TRoutes.dashboard, // المسار المبدئي حتى يقرر الـ Repository التوجيه
      getPages: AppRoutes.pages,
      //initialRoute: TRoutes.chooseUserType,
      initialBinding: BindingsBuilder(() {
        // الحقن هنا يضمن أن GetMaterialApp أصبح جاهزاً للاستخدام
        Get.put(AuthenticationRepository());
        Get.put(NetworkManager());
        Get.put(StoreController());
        Get.put(StoreOrderController());
        Get.put(SidebarController());
        Get.put(CategoryRepository());
        Get.put(AdminProfileController());
      }),
      // unknownRoute: ,
    );
  }
}
