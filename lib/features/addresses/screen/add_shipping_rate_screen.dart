import 'package:admin_store_app/features/addresses/controller/admin_shipping_controller.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddShippingRateScreen extends StatelessWidget {
  const AddShippingRateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AdminShippingController.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('ضبط تسعيرة شارع')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("التدرج الجغرافي"),
              _buildTextField(
                controller.govController,
                "المحافظة (مثلاً: مدينة غزة)",
                Icons.location_city,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller.cityController,
                "المدينة/الحي (مثلاً: الرمال)",
                Icons.location_on,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller.streetController,
                "الشارع (مثلاً: شارع الوحدة)",
                Icons.edit_road,
              ),
              const SizedBox(height: 25),

              _buildSectionTitle("التسعير والمعالم"),
              _buildTextField(
                controller.costController,
                "سعر التوصيل (₪)",
                Icons.delivery_dining,
                isNumber: true,
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller.landmarkController,
                      "أضف معلم مميز",
                      Icons.apartment,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: controller.addLandmark,
                    icon: const Icon(Icons.add),
                    color: TColors.primary.withValues(alpha: 0.1),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Obx(
                () => Wrap(
                  spacing: 8,
                  children: controller.tempLandmarks
                      .map(
                        (l) => Chip(
                          label: Text(l),
                          onDeleted: () => controller.tempLandmarks.remove(l),
                          backgroundColor: TColors.primary.withOpacity(0.1),
                        ),
                      )
                      .toList(),
                ),
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.submitShippingData,
                  /* style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),*/
                  child: const Text(
                    'حفظ في هيكلية العناوين',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: TColors.primary,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }
}
