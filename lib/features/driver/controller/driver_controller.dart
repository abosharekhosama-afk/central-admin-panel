import 'package:admin_store_app/data/repositories/delivery_epository.dart';
import 'package:admin_store_app/features/driver/model/driver_model.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class DriverController extends GetxController {
  static DriverController get instance => Get.find();
  final deliveryRepository = Get.put(DeliveryRepository());
  final _db = FirebaseFirestore.instance;

  final isLoading = true.obs;
  final RxList<DriverModel> allDrivers = <DriverModel>[].obs;
  final RxList<DriverModel> filteredDrivers = <DriverModel>[].obs;

  // حالة الفلتر الحالي
  final RxString currentFilter = 'الكل'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDrivers();
  }

  Future<void> fetchDrivers() async {
    try {
      isLoading.value = true;
      final snapshot = await _db
          .collection(DriverModel.driverCollectionName)
          .get();

      final drivers = snapshot.docs.map((doc) {
        final data = doc.data();
        return DriverModel(
          id: doc.id,
          name: data[DriverModel.fldName] ?? '',
          email: data[DriverModel.fldEmail] ?? '',
          phoneNumber: data[DriverModel.fldPhone] ?? '',
          profilePicture: data[DriverModel.fldImage] ?? '',
          isActive: data[DriverModel.fldIsActive] ?? false,
          role: data[DriverModel.fldRole] ?? 'driver',
          fcmToken: data[DriverModel.fldToken],
          createdAt: (data[DriverModel.fldCreatedAt] as Timestamp?)?.toDate(),
        );
      }).toList();

      allDrivers.assignAll(drivers);
      filterDrivers('الكل'); // الفلتر الافتراضي
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void filterDrivers(String status) {
    currentFilter.value = status;
    if (status == 'الكل') {
      filteredDrivers.assignAll(allDrivers);
    } else if (status == 'نشط') {
      filteredDrivers.assignAll(allDrivers.where((d) => d.isActive).toList());
    } else {
      filteredDrivers.assignAll(allDrivers.where((d) => !d.isActive).toList());
    }
  }

  /// دالة تغيير الحالة مع معالجة الأخطاء
  Future<void> changeDriverStatus(DriverModel driver, bool newStatus) async {
    try {
      // 1. بدء حالة التحميل (اختياري إذا أردت إظهار مؤشر)
      // TFullScreenLoader.openLoadingDialog('جاري تحديث الحالة...', TImages.docerAnimation);

      // 2. تحديث البيانات في Firebase
      await deliveryRepository.updateDriverStatus(driver.id, newStatus);

      // 3. تحديث البيانات محلياً في القائمة (Local State) لكي تنعكس فوراً في الواجهة
      driver.isActive = newStatus;

      // لتحديث الـ Obx في الواجهة
      allDrivers.refresh();
      filteredDrivers.refresh();

      // 4. رسالة نجاح
      TLoaders.successSnackBar(
        title: 'تم التحديث',
        message: 'تم تغيير حالة المندوب ${driver.name} بنجاح',
      );
    } catch (e) {
      // 5. معالجة الخطأ
      TLoaders.errorSnackBar(title: 'عذراً!', message: e.toString());
    } finally {
      // TFullScreenLoader.stopLoading();
    }
  }
}
