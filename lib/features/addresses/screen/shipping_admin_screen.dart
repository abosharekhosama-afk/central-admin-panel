import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:admin_store_app/core/common/widgets/shimmers/address_shimmer.dart';
import 'package:admin_store_app/features/addresses/controller/admin_shipping_controller.dart';
import 'package:admin_store_app/features/addresses/model/shipping_rate_model.dart';
import 'package:admin_store_app/features/addresses/screen/add_shipping_rate_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart'; // مكتبة أيقونات عصرية
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class ShippingAdminScreen extends StatelessWidget {
  const ShippingAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminShippingController());

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF), // خلفية هادئة جداً
      appBar: AppBar(
        title: const Text(
          'هيكلية الشحن والعناوين',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const AddShippingRateScreen()),
        backgroundColor: TColors.primary,
        label: const Text('إضافة منطقة', style: TextStyle(color: Colors.white)),
        icon: const Icon(Iconsax.add_circle, color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const TAddressShimmer();
        }

        if (controller.palestineAddressData.isEmpty) {
          return const Center(child: Text("لا توجد بيانات للعناوين حالياً"));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          itemCount: controller.palestineAddressData.keys.length,
          itemBuilder: (context, index) {
            String govName = controller.palestineAddressData.keys.elementAt(
              index,
            );
            var cities = controller.palestineAddressData[govName]!;
            return TDelayedFadeIn(
              delayInMilliseconds:
                  300 + (index * 100), // نفس منطق التأخير الخاص بك
              // تأخير تصاعدي لكل عنصر
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE3F2FD),
                      child: Icon(Iconsax.map_1, color: Colors.blue, size: 20),
                    ),
                    title: Text(
                      govName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    children: cities.entries.map((cityEntry) {
                      return _buildCitySection(
                        context,
                        cityEntry,
                        govName,
                        controller,
                      );
                    }).toList(),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildCitySection(
    BuildContext context,
    MapEntry cityEntry,
    String gov,
    AdminShippingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 8),
            child: Text(
              cityEntry.key,
              style: const TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          ...cityEntry.value.entries.map<Widget>((streetEntry) {
            ShippingRateModel shippingModel = streetEntry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.location, size: 18, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shippingModel.street,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "المعالم: ${shippingModel.landmarks.join('، ')}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    "${shippingModel.deliveryFee} ₪",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // أزرار التعديل والحذف
                  _buildActionButton(Iconsax.edit, Colors.blue, () {
                    // منطق التعديل
                    controller.editEntry(
                      gov,
                      cityEntry.key,
                      streetEntry.key,
                      shippingModel,
                    );
                  }),
                  _buildActionButton(Iconsax.trash, Colors.red, () {
                    // منطق الحذف مع رسالة تأكيد
                    controller.confirmDelete(
                      gov,
                      cityEntry.key,
                      streetEntry.key,
                    );
                  }),
                ],
              ),
            );
          }).toList(),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}







/*
class ShippingAdminScreen extends StatelessWidget {
  const ShippingAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminShippingController());

    return Scaffold(
      appBar: TAppBar(title: const Text('هيكلية العناوين والتسعير')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const AddShippingRateScreen()),
        label: const Text('إضافة منطقة/شارع'),
        icon: const Icon(Icons.add_location_alt_outlined),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.palestineAddressData.keys.length,
          itemBuilder: (context, index) {
            String govName = controller.palestineAddressData.keys.elementAt(
              index,
            );
            var cities = controller.palestineAddressData[govName]!;

            return ExpansionTile(
              title: Text(
                govName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              leading: const Icon(Icons.map_outlined, color: Colors.teal),
              children: cities.entries.map((cityEntry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ExpansionTile(
                    title: Text(
                      cityEntry.key,
                      style: const TextStyle(color: Colors.blueGrey),
                    ),
                    children: cityEntry.value.entries.map((streetEntry) {
                      return ListTile(
                        title: Text(streetEntry.key),
                        subtitle: Text(
                          "المعالم: ${streetEntry.value['landmarks'].join(', ')}",
                        ),
                        trailing: Text(
                          "${streetEntry.value['fee']} ₪",
                          style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }).toList(),
            );
          },
        );
      }),
    );
  }
}
*/