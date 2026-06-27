import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/features/addresses/controller/address_controller.dart';
import 'package:admin_store_app/features/addresses/screen/add_address_screen_mobile.dart';
import 'package:admin_store_app/features/addresses/screen/widget/single_address_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class AddressScreenMobile extends StatelessWidget {
  const AddressScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AddressController());

    return Scaffold(
      // زر إضافة عنوان جديد
      floatingActionButton: FloatingActionButton(
        backgroundColor: TColors.primary, // المينت جرين
        onPressed: () => Get.to(() => const AddAddressScreenMobile()),
        child: const Icon(Iconsax.add, color: Colors.white),
      ),
      appBar: TAppBar(
        title: Text(
          'إدارة عناوين التوصيل',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.allAddresses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.location_slash, size: 80, color: TColors.grey),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  const Text('لا توجد عناوين مضافة بعد'),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: controller.allAddresses.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: TSizes.spaceBtwItems),
            itemBuilder: (context, index) {
              final address = controller.allAddresses[index];
              return TSingleAddressCard(
                address: address,

                //onTap: () => controller.selectAddress(address),
                //onDelete: () => controller.deleteAddress(address.id),
                onEdit: () =>
                    Get.to(() => AddAddressScreenMobile(address: address)),
                onTap: () {},
                onDelete: () {},
              );
            },
          );
        }),
      ),
    );
  }
}
