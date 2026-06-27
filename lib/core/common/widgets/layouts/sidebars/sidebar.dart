import 'package:admin_store_app/core/common/widgets/images/t_circular_image.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/menu/menu_item.dart';
import 'package:admin_store_app/core/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:admin_store_app/features/AdminRequests/screen/AdminRequestsDashboardScreen.dart';
import 'package:admin_store_app/features/BankNotification/screen/NotificationsScreen.dart';
import 'package:admin_store_app/features/Refund/screen/RefundManagementScreen.dart';
import 'package:admin_store_app/features/addresses/screen/shipping_admin_screen.dart';
import 'package:admin_store_app/features/addresses/screen/shipping_matrix_screen.dart';
import 'package:admin_store_app/features/banners/views/banners_screen_mobile.dart';
import 'package:admin_store_app/features/categories/views/all_categories_screen_mobile.dart';
import 'package:admin_store_app/features/dashboard/views/dashboard_screen.dart';
import 'package:admin_store_app/features/driver/screen/drivers_screen.dart';
import 'package:admin_store_app/features/drliveryed/storeReady/ready_stores_screen.dart';
import 'package:admin_store_app/features/merchants/views/AdminPaymentReviewScreen.dart';
import 'package:admin_store_app/features/notification/screen/notification_admin_screen.dart';
import 'package:admin_store_app/features/orders/views/final_delivery_screen.dart';
import 'package:admin_store_app/features/stores/views/stores_list_screen.dart';
import 'package:admin_store_app/features/users/views/AllUsersScreen.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SidebarController());

    return Drawer(
      shape: BeveledRectangleBorder(),
      child: Container(
        decoration: BoxDecoration(
          color: TColors.white,
          border: Border(right: BorderSide(color: TColors.grey, width: 1)),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TCircularImage(
                width: 100,
                height: 100,
                image: TImages.darkAppLogo,
                backgroundColor: Colors.transparent,
              ),

              SizedBox(height: TSizes.spaceBtwSections),
              Padding(
                padding: const EdgeInsets.all(TSizes.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "MENU",
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.apply(letterSpacingDelta: 1.2),
                    ),

                    TMenuItem(
                      routs: TRoutes.dashboard,
                      screen: DashboardScreen(),
                      icon: Iconsax.music_dashboard5,
                      itemName: "الرئيسية",
                    ),
                    TMenuItem(
                      routs: TRoutes.categories,
                      screen: AllCategoriesScreenMobile(),
                      icon: Iconsax.category5,
                      itemName: "التصميفات",
                    ),
                    TMenuItem(
                      routs: TRoutes.banners,
                      screen: BannersScreenMobile(),
                      icon: Iconsax.screenmirroring5,
                      itemName: "الافتات",
                    ),
                    TMenuItem(
                      routs: TRoutes.store,
                      screen: StoresListScreen(),
                      icon: Iconsax.story4,
                      itemName: "المتاجر",
                    ),
                    TMenuItem(
                      routs: TRoutes.allUsersScreen,
                      screen: AllUsersScreen(),
                      icon: Iconsax.user5,
                      itemName: "المستخدمين",
                    ),
                    TMenuItem(
                      routs: TRoutes.driver,
                      screen: DriversScreen(),
                      icon: Iconsax.driver5,
                      itemName: "المناديب",
                    ),
                    TMenuItem(
                      routs: TRoutes.finalDelivery,
                      screen: FinalDeliveryScreen(),
                      icon: Iconsax.box5,
                      itemName: "الطلبات",
                    ),
                    TMenuItem(
                      routs: TRoutes.readyStoresScreen,
                      screen: ReadyStoresScreen(),
                      icon: Iconsax.strongbox5,
                      itemName: "طلبات المتاجر الجاهزة",
                    ),
                    TMenuItem(
                      routs: TRoutes.adminRequestsDashboardScreen,
                      screen: AdminRequestsDashboardScreen(),
                      icon: Iconsax.document5,
                      itemName: "طلبات الالغاء المعلقة",
                    ),
                    TMenuItem(
                      routs: TRoutes.adminPaymentReviewScreen,
                      screen: AdminPaymentReviewScreen(),
                      icon: Iconsax.receive_square5,
                      itemName: "طلبات تاكيد الدفع",
                    ),
                    TMenuItem(
                      routs: TRoutes.refundScreen,
                      screen: RefundScreen(),
                      icon: Iconsax.transaction_minus5,
                      itemName: "المالية",
                    ),
                    TMenuItem(
                      routs: TRoutes.notificationsBankScreen,
                      screen: NotificationsBankScreen(),
                      icon: Iconsax.bank5,
                      itemName: "معاملات بنكية",
                    ),
                    TMenuItem(
                      routs: TRoutes.notification,
                      screen: NotificationAdminScreen(),
                      icon: Iconsax.notification5,
                      itemName: "الاشعارات",
                    ),
                    TMenuItem(
                      routs: TRoutes.shippingAddresses,
                      screen: ShippingAdminScreen(),
                      icon: Iconsax.ship5,
                      itemName: "عناوين الشحن",
                    ),
                    TMenuItem(
                      routs: TRoutes.shippingMatrixScreen,
                      screen: ShippingMatrixScreen(),
                      icon: Iconsax.ship5,
                      itemName: "مصفوفة الشحن",
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
