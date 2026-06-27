import 'package:admin_store_app/core/common/widgets/layouts/templates/sitelayout.dart';
import 'package:admin_store_app/features/AdminRequests/screen/AdminRequestsDashboardScreen.dart';
import 'package:admin_store_app/features/BankNotification/screen/NotificationsScreen.dart';
import 'package:admin_store_app/features/Refund/screen/RefundManagementScreen.dart';
import 'package:admin_store_app/features/addresses/screen/add_address_screen_mobile.dart';
import 'package:admin_store_app/features/addresses/screen/add_shipping_rate_screen.dart';
import 'package:admin_store_app/features/addresses/screen/address_screen_mobile.dart';
import 'package:admin_store_app/features/addresses/screen/shipping_admin_screen.dart';
import 'package:admin_store_app/features/addresses/screen/shipping_matrix_screen.dart';
import 'package:admin_store_app/features/admin/screen/forget_password_screen.dart';
import 'package:admin_store_app/features/admin/screen/login_screen.dart';
import 'package:admin_store_app/features/admin/screen/profile_screen.dart';
import 'package:admin_store_app/features/admin/screen/reset_password_screen.dart';
import 'package:admin_store_app/features/admin/screen/signup_screen.dart';
import 'package:admin_store_app/features/admin/screen/verify_email_screen.dart';
import 'package:admin_store_app/features/banners/views/banners_screen_mobile.dart';
import 'package:admin_store_app/features/banners/views/create_banner_screen_mobile.dart';
import 'package:admin_store_app/features/categories/views/all_categories_screen_mobile.dart';
import 'package:admin_store_app/features/driver/screen/drivers_screen.dart';
import 'package:admin_store_app/features/drliveryed/storeReady/ready_stores_screen.dart';
import 'package:admin_store_app/features/merchants/views/AdminPaymentReviewScreen.dart';
import 'package:admin_store_app/features/notification/screen/notification_admin_screen.dart';
import 'package:admin_store_app/features/orders/views/final_delivery_screen.dart';
import 'package:admin_store_app/features/orders/views/orders/Orders/order_tap.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/features/stores/views/product_details/product_details.dart';
import 'package:admin_store_app/features/stores/views/store_products_screen.dart';
import 'package:admin_store_app/features/stores/views/stores_list_screen.dart';
import 'package:admin_store_app/features/stores/views/wallet_screen.dart';
import 'package:admin_store_app/features/users/views/AllUsersScreen.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';

class AppRoutes {
  static final List<GetPage> pages = [
    // شاشة تسجيل الدخول (بدون Middleware لأنها البداية)
    GetPage(name: TRoutes.login, page: () => const LoginScreen()),
    GetPage(name: TRoutes.register, page: () => const SignupScreen()),
    GetPage(
      name: TRoutes.forgetPassword,
      page: () => const ForgetPasswordScreen(),
    ),
    GetPage(
      name: TRoutes.resetPassword,
      page: () => const ResetPasswordScreen(),
    ),
    GetPage(name: TRoutes.verifyEmail, page: () => const VerifyEmailScreen()),
    GetPage(
      name: TRoutes.categories,
      page: () => const AllCategoriesScreenMobile(),
    ),
    GetPage(name: TRoutes.banners, page: () => const BannersScreenMobile()),
    GetPage(name: TRoutes.store, page: () => const StoresListScreen()),
    GetPage(
      name: TRoutes.addBanner,
      page: () => const CreateBannerScreenMobile(),
    ),
    GetPage(
      name: TRoutes.addAddress,
      page: () => const AddAddressScreenMobile(),
    ),
    GetPage(name: TRoutes.addresses, page: () => const AddressScreenMobile()),
    GetPage(
      name: TRoutes.shippingAddresses,
      page: () => const ShippingAdminScreen(),
    ),
    GetPage(
      name: TRoutes.addShippingAddress,
      page: () => const AddShippingRateScreen(),
    ),

    GetPage(
      name: TRoutes.dashboard,
      page: () => TSitelayout(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.productScreen,
      page: () => StoreProductsScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.productDetailsScreen,
      page: () => ProductDetails(
        product: ProductModel.empty(),
      ), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.orderTap,
      page: () => OrderTap(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.profile,
      page: () => AdminProfileScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.notification,
      page: () => NotificationAdminScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.driver,
      page: () => DriversScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.finalDelivery,
      page: () => FinalDeliveryScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.readyStoresScreen,
      page: () => ReadyStoresScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.refundScreen,
      page: () => RefundScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.notificationsBankScreen,
      page: () => NotificationsBankScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.allUsersScreen,
      page: () => AllUsersScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.walletScreen,
      page: () => WalletScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.adminRequestsDashboardScreen,
      page: () => AdminRequestsDashboardScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.adminPaymentReviewScreen,
      page: () => AdminPaymentReviewScreen(), // هي التي ستحتوي على كل شيء
    ),
    GetPage(
      name: TRoutes.shippingMatrixScreen,
      page: () => ShippingMatrixScreen(), // هي التي ستحتوي على كل شيء
    ),

    // شاشات لوحة التحكم (محمية بالـ Middleware)
    /*GetPage(
      name: TRoutes.dashboard,
      page: () => const DashboardScreen(), // شاشة الإحصائيات
      middlewares: [RouteMiddleware()],
    ),
    GetPage(
      name: TRoutes.merchants,
      page: () => const MerchantsScreen(), // شاشة إدارة التجار
      middlewares: [RouteMiddleware()],
    ),*/
    // أضف باقي المسارات هنا بنفس الطريقة...
  ];
}
