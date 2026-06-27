import 'dart:async';
import 'package:admin_store_app/data/repositories/delivery_epository.dart';
import 'package:admin_store_app/features/orders/models/order_model.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:get/get.dart';

class FinalDeliveryController extends GetxController {
  static FinalDeliveryController get instance => Get.find();
  final repository = Get.put(DeliveryRepository());
  var isLoading = true.obs;
  var mainOrders = <OrderModel>[].obs;
  StreamSubscription? _orderSubscription;

  @override
  void onInit() {
    super.onInit();
    fetchShippedOrders();
  }

  void fetchShippedOrders() {
    try {
      isLoading.value = true;

      // إلغاء أي اشتراك قديم لتجنب تسريب الذاكرة
      _orderSubscription?.cancel();

      _orderSubscription = repository.getShippedOrdersStream().listen(
        (orders) {
          mainOrders.assignAll(orders);
          isLoading.value = false;
          print("✅ جلب بنجاح: ${orders.length} طلب");
        },
        onError: (error) {
          isLoading.value = false;
          TLoaders.errorSnackBar(
            title: 'خطأ في جلب البيانات',
            message: error.toString(),
          );
        },
      );
    } catch (e) {
      isLoading.value = false;
      TLoaders.errorSnackBar(title: 'خطأ مفاجئ', message: e.toString());
    }
  }

  Future<bool> completeFinalDelivery(String orderId, String inputCode) async {
    try {
      // إظهار لودر الشاشة كاملة لعملية التحديث
      final correctCode = await repository.getDeliveryCode(orderId);

      if (inputCode == correctCode) {
        await repository.updateOrderStatusToDelivered(orderId);
        return true;
      }
      return false;
    } catch (e) {
      TLoaders.errorSnackBar(title: 'فشل التحديث', message: e.toString());
      return false;
    }
  }

  @override
  void onClose() {
    _orderSubscription
        ?.cancel(); // ضروري جداً لإيقاف الـ Stream عند إغلاق الصفحة
    super.onClose();
  }
}
