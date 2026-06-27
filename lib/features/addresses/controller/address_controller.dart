import 'package:admin_store_app/data/repositories/address_repository.dart';
import 'package:admin_store_app/features/addresses/model/address_model.dart';
import 'package:admin_store_app/utils/constants/address_data.dart';
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/popups/full_screen_loader_copy.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class AddressController extends GetxController {
  static AddressController get instance => Get.find();

  // الروابط
  final repository = Get.put(AddressRepository());

  // المتغيرات
  RxBool isLoading = false.obs;
  RxList<AddressModel> allAddresses = <AddressModel>[].obs;

  // Controllers
  final phoneController = TextEditingController();
  final landmarkController = TextEditingController();
  final costController = TextEditingController();
  GlobalKey<FormState> addressFormKey = GlobalKey<FormState>();

  // Text Controllers للإضافة والتعديل
  final nameController = TextEditingController();

  // اختيار العناوين من الخريطة
  var selectedGovernorate = "".obs;
  var selectedCity = "".obs;
  RxList<String> cities = <String>[].obs;

  @override
  void onInit() {
    fetchAddresses();
    super.onInit();
  }

  // تحديث قائمة المدن عند تغيير المحافظة
  void updateCities(String? gov) {
    selectedGovernorate.value = gov ?? "";
    selectedCity.value = "";
    if (gov != null) {
      cities.assignAll(palestineAddressData[gov]!.keys.toList());
      // تسعيرة افتراضية بناءً على المنطقة
      if (gov == "مدينة غزة") {
        costController.text = "10";
      } else {
        costController.text = "15";
      }
    }
  }

  Future<void> fetchAddresses() async {
    try {
      isLoading.value = true;
      final result = await repository.getAllAddresses();
      allAddresses.assignAll(result);
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveAddress(String? existingId) async {
    try {
      if (!addressFormKey.currentState!.validate()) return;
      if (selectedGovernorate.isEmpty || selectedCity.isEmpty) {
        TLoaders.warningSnackBar(
          title: 'العنوان ناقص',
          message: 'يرجى اختيار المنطقة من القائمة',
        );
        return;
      }

      TFullScreenLoader.openLoadingDialog(
        'جاري الحفظ...',
        TImages.docerAnimation,
      );

      final id = existingId ?? DateTime.now().millisecondsSinceEpoch.toString();
      final address = AddressModel(
        id: id,
        name: "${selectedGovernorate.value} - ${selectedCity.value}",
        phoneNumber: phoneController.text.trim(),
        landmark: landmarkController.text.trim(),
        shippingCost: double.tryParse(costController.text) ?? 0.0,
      );

      await repository.saveAddress(address, id);
      await fetchAddresses();

      TFullScreenLoader.stopLoading();
      Get.back();
      TLoaders.successSnackBar(
        title: 'تم بنجاح',
        message: 'تم حفظ العنوان والتسعيرة',
      );
      _resetFields();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'فشل العملية', message: e.toString());
    }
  }

  void _resetFields() {
    phoneController.clear();
    landmarkController.clear();
    costController.clear();
    selectedGovernorate.value = "";
    selectedCity.value = "";
  }
}








/*
class AddressController extends GetxController {
  static AddressController get instance => Get.find();

  // Observable Variables
  final RxList<AddressModel> allAddresses = <AddressModel>[].obs;
  final RxBool isLoading = false.obs;

  // Text Controllers للإضافة والتعديل
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final landmarkController = TextEditingController();
  final costController = TextEditingController();
  GlobalKey<FormState> addressFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    fetchAddresses();
    super.onInit();
  }

  // جلب العناوين
  Future<void> fetchAddresses() async {
    try {
      isLoading.value = true;
      // هنا تضع كود جلب البيانات من Supabase/Firebase
      // final addresses = await _repository.getAddresses();
      // allAddresses.assignAll(addresses);
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ في التحميل', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // إضافة أو تحديث عنوان
  Future<void> saveAddress(String? addressId) async {
    try {
      if (!addressFormKey.currentState!.validate()) return;

      TFullScreenLoader.openLoadingDialog(
        'جاري حفظ البيانات...',
        TImages.docerAnimation,
      );

      final newAddress = AddressModel(
        id: addressId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: nameController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        landmark: landmarkController.text.trim(),
        shippingCost: double.parse(costController.text.trim()),
      );

      // كود الحفظ في قاعدة البيانات هنا
      // await _repository.addAddress(newAddress);

      fetchAddresses();
      Get.back(); // إغلاق الواجهة
      TLoaders.successSnackBar(
        title: 'تم بنجاح',
        message: 'تم حفظ العنوان والتسعير بنجاح',
      );

      refreshFields();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'حدث خطأ', message: e.toString());
    }
  }

  void refreshFields() {
    nameController.clear();
    phoneController.clear();
    landmarkController.clear();
    costController.clear();
  }

  // دالة الحذف مع تأكيد من المستخدم
  Future<void> deleteAddress(String id) async {
    try {
      Get.defaultDialog(
        title: 'حذف العنوان',
        // message:
        //    'هل أنت متأكد من حذف هذا العنوان وتغيير تسعيرة التوصيل الخاصة به؟',
        onConfirm: () async {
          // كود الحذف من Supabase/Firebase
          // await _repository.deleteAddress(id);
          allAddresses.removeWhere((address) => address.id == id);
          Get.back(); // إغلاق الديالوج
          TLoaders.successSnackBar(
            title: 'تم الحذف',
            message: 'تم إزالة العنوان بنجاح',
          );
        },
      );
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    }
  }

  // دالة اختيار العنوان (تستخدم في تطبيق المشتري)
  void selectAddress(AddressModel selectedAddress) {
    for (var address in allAddresses) {
      address.selectedAddress = false;
    }
    selectedAddress.selectedAddress = true;
    allAddresses.refresh(); // لتحديث الواجهة فوراً
  }
}
*/