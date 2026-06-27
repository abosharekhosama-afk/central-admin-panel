import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/features/addresses/controller/address_controller.dart';
import 'package:admin_store_app/features/addresses/model/address_model.dart';
import 'package:admin_store_app/utils/constants/address_data.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AddAddressScreenMobile extends StatelessWidget {
  final AddressModel? address;
  const AddAddressScreenMobile({super.key, this.address});

  @override
  Widget build(BuildContext context) {
    final controller = AddressController.instance;
    // إذا كان تعديل، نملأ البيانات
    if (address != null) {
      controller.phoneController.text = address!.phoneNumber;
      controller.landmarkController.text = address!.landmark;
      controller.costController.text = address!.shippingCost.toString();
    }

    return Scaffold(
      appBar: TAppBar(
        title: Text(address == null ? 'إضافة منطقة' : 'تعديل منطقة'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Form(
          key: controller.addressFormKey,
          child: Column(
            children: [
              // اختيار المحافظة
              DropdownButtonFormField<String>(
                value: controller.selectedGovernorate.value.isEmpty
                    ? null
                    : controller.selectedGovernorate.value,
                items: palestineAddressData.keys
                    .map(
                      (gov) => DropdownMenuItem(value: gov, child: Text(gov)),
                    )
                    .toList(),
                onChanged: (val) => controller.updateCities(val),
                decoration: const InputDecoration(
                  labelText: 'المحافظة',
                  prefixIcon: Icon(Iconsax.map),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              // اختيار الحي
              Obx(
                () => DropdownButtonFormField<String>(
                  value: controller.selectedCity.value.isEmpty
                      ? null
                      : controller.selectedCity.value,
                  items: controller.cities
                      .map(
                        (city) =>
                            DropdownMenuItem(value: city, child: Text(city)),
                      )
                      .toList(),
                  onChanged: (val) => controller.selectedCity.value = val ?? "",
                  decoration: const InputDecoration(
                    labelText: 'المدينة/الحي',
                    prefixIcon: Icon(Iconsax.global),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              TextFormField(
                controller: controller.phoneController,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف للتواصل',
                  prefixIcon: Icon(Iconsax.call),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              TextFormField(
                controller: controller.landmarkController,
                decoration: const InputDecoration(
                  labelText: 'معالم المنطقة (بالقرب من...)',
                  prefixIcon: Icon(Iconsax.building),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              TextFormField(
                controller: controller.costController,
                decoration: const InputDecoration(
                  labelText: 'سعر التوصيل (₪)',
                  prefixIcon: Icon(Iconsax.money),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => controller.saveAddress(address?.id),
                  child: const Text('حفظ البيانات'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}














/*
class AddAddressScreenMobile extends StatelessWidget {
  final AddressModel? address; // إذا كان فارغاً فهي إضافة، وإذا وجد فهو تعديل
  const AddAddressScreenMobile({super.key, this.address});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AddressController());
    if (address != null) {
      controller.nameController.text = address!.name;
      controller.costController.text = address!.shippingCost.toString();
      // تعبئة باقي الحقول...
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(address == null ? 'إضافة منطقة جديدة' : 'تعديل المنطقة'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Form(
            key: controller.addressFormKey,
            child: Column(
              children: [
                // حقل اسم المنطقة
                TextFormField(
                  controller: controller.nameController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.location),
                    labelText: 'اسم المنطقة (العنوان)',
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'يرجى إدخال اسم المنطقة' : null,
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),

                // حقل سعر التوصيل
                TextFormField(
                  controller: controller.costController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.money_send),
                    labelText: 'سعر التوصيل',
                    suffixText: '₪',
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'يرجى تحديد السعر' : null,
                ),
                const SizedBox(height: TSizes.spaceBtwInputFields),

                // حقل المعالم (الجديد)
                TextFormField(
                  controller: controller.landmarkController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.building),
                    labelText: 'أقرب معلم (مثال: بجوار مسجد... )',
                  ),
                ),
                const SizedBox(height: TSizes.spaceBtwSections),

                // زر الحفظ
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => controller.saveAddress(address?.id),
                    child: const Text('حفظ البيانات'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
*/