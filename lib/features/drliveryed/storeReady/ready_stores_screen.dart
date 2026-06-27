import 'package:admin_store_app/features/drliveryed/controller/ready_stores_controller.dart';
import 'package:admin_store_app/features/drliveryed/storeDetails/store_orders_details_screen.dart';
import 'package:admin_store_app/features/stores/models/address_model.dart';
import 'package:admin_store_app/features/stores/models/user_stor_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:admin_store_app/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ReadyStoresScreen extends StatelessWidget {
  const ReadyStoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReadyStoresController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("المتاجر الجاهزة للاستلام"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildLocationFilter(controller, context),

          /*
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: cities.length,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemBuilder: (context, index) {
                return Obx(() {
                  bool isSelected =
                      controller.selectedCity.value == cities[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: ChoiceChip(
                      label: Text(cities[index]),
                      selected: isSelected,
                      onSelected: (val) =>
                          controller.selectedCity.value = cities[index],
                      selectedColor: Colors.blueAccent,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  );
                });
              },
            ),
          ),
*/
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.filteredStores.isEmpty) {
                return const Center(
                  child: Text("لا توجد طلبات في هذه المنطقة"),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                itemCount: controller.filteredStores.length,
                itemBuilder: (context, index) {
                  final store = controller.filteredStores[index];
                  final int ordersCount = store['ordersCount'] ?? 0;
                  final storAddress = AddressModel.fromMap(
                    store[StoreModel.getAddressModel],
                  );
                  final bool isHighPriority = ordersCount >= 10;

                  return GestureDetector(
                    onTap: () => Get.to(
                      () => StoreOrdersDetailsScreen(
                        storeId: store[StoreModel.getStoreId],
                        storeName: store[StoreModel.getStorName],
                      ),
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: THelperFunctions.isDarkMode(context)
                            ? TColors.darkerGrey
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: isHighPriority
                                ? Colors.red.withOpacity(0.1)
                                : Colors.black.withOpacity(0.04),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        border: Border.all(
                          color: isHighPriority
                              ? Colors.red.withOpacity(0.3)
                              : TColors.grey.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            // خلفية خفيفة جداً تعطي انطباع بصري عن الحالة
                            Positioned(
                              left: -20,
                              top: -20,
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: isHighPriority
                                    ? Colors.red.withAlpha(10)
                                    : TColors.primary.withAlpha(10),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // 1. أيقونة المتجر بتصميم مميز
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: isHighPriority
                                          ? Colors.red.shade50
                                          : TColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      Iconsax.shop,
                                      color: isHighPriority
                                          ? Colors.red
                                          : TColors.primary,
                                      size: 30,
                                    ),
                                  ),
                                  const SizedBox(width: 16),

                                  // 2. تفاصيل المتجر
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          store[StoreModel.getStorName],
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Iconsax.location,
                                              size: 14,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                storAddress.subAddress,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelMedium
                                                    ?.copyWith(
                                                      color: Colors.grey,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  // 3. مؤشر عدد الطلبات (Badge)
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isHighPriority
                                              ? Colors.red
                                              : TColors.primary,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  (isHighPriority
                                                          ? Colors.red
                                                          : TColors.primary)
                                                      .withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              "$ordersCount",
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const Text(
                                              "طلبات",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );

              /*
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller
                    .filteredStores
                    .length, // 🌟 تم التعديل هنا من allReadyStores إلى filteredStores
                itemBuilder: (context, index) {
                  //final store = controller.allReadyStores[index];
                  final store = controller.filteredStores[index];
                  final int ordersCount =
                      store['ordersCount'] ?? 0; // جلب عدد الطلبات
                  final storAddress = AddressModel.fromMap(
                    store[StoreModel.getAddressModel],
                  );
                  return Card(
                    elevation: ordersCount >= 5
                        ? 5
                        : 2, // زيادة الظل للمتاجر المهمة
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: ordersCount >= 5
                          ? BorderSide(
                              color: Colors.orange.shade300,
                              width: 1.5,
                            ) // إطار خفيف
                          : BorderSide.none,
                    ),

                    child: ListTile(
                      title: Text(
                        store[StoreModel.getStorName],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        storAddress.subAddress,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: CircleAvatar(
                        backgroundColor: ordersCount >= 10
                            ? Colors.red
                            : Colors.blueAccent,
                        child: Text(
                          "${store['ordersCount']}",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      onTap: () => Get.to(
                        () => StoreOrdersDetailsScreen(
                          storeId: store[StoreModel.getStoreId],
                          storeName: store[StoreModel.getStorName],
                        ),
                      ),
                    ),
                  );
                },
              );
           */
            }),
          ),
        ],
      ),
    );
  }
}

Widget _buildLocationFilter(
  ReadyStoresController controller,
  BuildContext context,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "تصفية المتاجر حسب الموقع",
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: TSizes.spaceBtwItems),

        Row(
          children: [
            // 1. القائمة المنسدلة (المحافظة) - تأخذ مساحة 40% من العرض مثلاً
            Expanded(
              flex: 1,
              child: Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: THelperFunctions.isDarkMode(context)
                        ? TColors.darkerGrey
                        : TColors.softGrey,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: TColors.grey.withOpacity(0.3)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      borderRadius: BorderRadius.circular(TSizes.buttonRadius),
                      value: controller.selectedCity.value,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: TColors.primary,
                      ),
                      items: controller.addressData.keys.map((String gov) {
                        return DropdownMenuItem<String>(
                          value: gov,
                          child: Text(
                            gov,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) controller.updateCity(val);
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            // 2. تابات المناطق (المدن) - تأخذ المساحة المتبقية
            Expanded(
              flex: 3,
              child: Obx(() {
                final cities = controller.currentDistrictCities;
                return SizedBox(
                  height: 45,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: cities.length,
                    itemBuilder: (context, index) {
                      final city = cities[index];
                      return Obx(() {
                        final isSelected =
                            controller.selectedDistrict.value == city;
                        return GestureDetector(
                          onTap: () => controller.updateDistrict(city),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? TColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? TColors.primary
                                    : TColors.grey.withOpacity(0.5),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                city,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected
                                      ? Colors.white
                                      : (THelperFunctions.isDarkMode(context)
                                            ? Colors.white70
                                            : Colors.black87),
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ],
    ),
  );
}

/*
Widget _buildLocationFilter(
  ReadyStoresController controller,
  BuildContext context,
) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
    decoration: BoxDecoration(
      color: isDark ? Colors.grey[900] : Colors.white,
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(20),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha((0.05 * 255).round()),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      children: [
        Row(
          children: [
            // 1. القائمة المنسدلة الاحترافية (المحافظة)
            Expanded(
              flex: 1,
              child: Obx(() {
                final governorates = palestineAddressData.keys.toList();
                final selectedValue = controller.selectedGov.value;

                return DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    // في الإصدارات الحديثة نستخدم items التي تأخذ DropdownItem وليس DropdownMenuItem
                    items: governorates
                        .map(
                          (String gov) => DropdownItem<String>(
                            value: gov,
                            child: Text(
                              gov,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),

                    // في الإصدارات الحديثة، القيمة المحددة توضع داخل value داخل الـ value المباشر (تأكد من تحديث المكتبة لآخر إصدار)
                    // إذا استمر الخطأ في 'value' جرب تغييره إلى 'selectedValue' حسب توثيق الإصدار الذي لديك
                    /*value: governorates.contains(selectedValue)
                        ? selectedValue
                        : null,
*/
                    onChanged: (String? val) {
                      if (val != null) controller.updateGovernorate(val);
                    },

                    // إعدادات الزر (Button Config)
                    buttonStyleData: ButtonStyleData(
                      height: 45,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.blueAccent.withAlpha(
                            (0.2 * 255).round(),
                          ),
                        ),
                        color: Colors.blueAccent.withAlpha(
                          (0.05 * 255).round(),
                        ),
                      ),
                    ),

                    // إعدادات القائمة (Dropdown Config)
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: Theme.of(context).cardColor,
                      ),
                      elevation: 8,
                    ),

                    // إعدادات العناصر (Menu Item Config)
                    menuItemStyleData: const MenuItemStyleData(),

                    iconStyleData: const IconStyleData(
                      icon: Icon(
                        Icons.location_on_rounded,
                        color: Colors.blueAccent,
                        size: 18,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(width: 10),

            // 2. تابات المناطق الحديثة (Modern Animated Tabs)
            Expanded(
              flex: 3,
              child: Obx(() {
                final cities = [
                  "الكل",
                  ...palestineAddressData[controller.selectedGov.value]!.keys,
                ];
                return SizedBox(
                  height: 45,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: cities.length,
                    itemBuilder: (context, index) {
                      final city = cities[index];
                      return Obx(() {
                        final isSelected =
                            controller.selectedCity.value == city;
                        return GestureDetector(
                          onTap: () {
                            controller.selectedCity.value = city;
                            controller.filterStores();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? const LinearGradient(
                                      colors: [Colors.blueAccent, Colors.blue],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              color: isSelected
                                  ? null
                                  : Colors.grey.withAlpha((0.1 * 255).round()),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.blueAccent.withAlpha(
                                          (0.3 * 255).round(),
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Center(
                              child: Text(
                                city,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? Colors.white
                                      : (isDark
                                            ? Colors.white70
                                            : Colors.black87),
                                ),
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ],
    ),
  );
}
*/
/*
Widget _buildLocationFilter(
  ReadyStoresController controller,
  BuildContext context,
) {
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(color: Colors.black.withAlpha((0.05 * 255).round()), blurRadius: 10),
      ],
    ),
    child: Row(
      children: [
        // 1. منسدلة المحافظات (أيقونة + نص)
        Expanded(
          flex: 1,
          child: Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.selectedGov.value,
                  isExpanded: true,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  items: palestineAddressData.keys
                      .map(
                        (gov) => DropdownMenuItem(value: gov, child: Text(gov)),
                      )
                      .toList(),
                  onChanged: (val) => controller.updateGovernorate(val!),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 8),

        // 2. تابات المناطق
        Expanded(
          flex: 3,
          child: Obx(() {
            final cities = [
              "الكل",
              ...palestineAddressData[controller.selectedGov.value]!.keys,
            ];
            return SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: cities.length,
                itemBuilder: (context, index) {
                  final city = cities[index];
                  return Obx(() {
                    final isSelected = controller.selectedCity.value == city;
                    return Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ChoiceChip(
                        label: Text(
                          city,
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (val) {
                          controller.selectedCity.value = city;
                          controller.filterStores();
                        },
                        selectedColor: Colors.blueAccent,
                        backgroundColor: Colors.grey.shade100,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
              {
     );
                  });
                },
              ),
      
  }      );
          }),
        ),
      ],
    ),
  );
}
*/
Widget _buildPriorityTag(int count) {
  if (count < 5) {
    return const SizedBox.shrink(); // لا يظهر شيء إذا كانت الطلبات أقل من 5
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.orange.shade100, // لون هادئ لا يزعج العين
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.orange.shade700, width: 1),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.flash_on, size: 14, color: Colors.orange.shade900),
        const SizedBox(width: 4),
        Text(
          "أولوية: طلبات كثيرة",
          style: TextStyle(
            color: Colors.orange.shade900,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
