import 'package:admin_store_app/data/repositories/product_repository.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductController extends GetxController {
  static ProductController get instance => Get.find();
  final String storeId;
  ProductController({required this.storeId});
  final _db = FirebaseFirestore.instance;
  final productRepository = Get.put(ProductRepository());

  RxList<ProductModel> products = <ProductModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchStoreProducts(storeId); // استبدله بمعرف المتجر الحالي
    super.onInit();
  }

  // جلب المنتجات مع معالجة الأخطاء
  Future<void> fetchStoreProducts(String storeId) async {
    try {
      isLoading.value = true;
      final fetchedProducts = await productRepository.getProductsByStore(
        storeId,
      );
      products.assignAll(fetchedProducts);
    } catch (e) {
      Get.snackbar("خطأ", "فشل جلب المنتجات: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  // تغيير حالة ظهور منتج واحد
  Future<void> toggleProductVisibility(ProductModel product) async {
    try {
      final newStatus = product.productVisibility == ProductVisibility.published
          ? ProductVisibility.hidden
          : ProductVisibility.published;

      await _db.collection("Products").doc(product.id).update({
        'ProductVisibility': newStatus.name,
      });

      // تحديث القائمة محلياً لتسريع الواجهة
      int index = products.indexWhere((p) => p.id == product.id);
      products[index].productVisibility = newStatus;
      products.refresh();

      Get.snackbar("نجاح", "تم تحديث حالة المنتج بنجاح");
    } catch (e) {
      Get.snackbar("خطأ", "فشل التحديث: ${e.toString()}");
    }
  }

  // إخفاء جميع منتجات المتجر
  Future<void> hideAllProducts() async {
    try {
      isLoading.value = true;
      WriteBatch batch = _db.batch();

      for (var product in products) {
        var ref = _db.collection("Products").doc(product.id);
        batch.update(ref, {'ProductVisibility': ProductVisibility.hidden.name});
      }

      await batch.commit();

      // تحديث الحالة محلياً
      for (var p in products) {
        p.productVisibility = ProductVisibility.hidden;
      }
      products.refresh();

      Get.snackbar("نجاح", "تم إخفاء جميع منتجات المتجر");
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء التحديث الجماعي");
    } finally {
      isLoading.value = false;
    }
  }

  String getProductPrice(ProductModel product) {
    double smallesPrice = double.infinity;
    double largesPrice = 0.0;

    if (product.isSingleProduct) {
      return (product.salePrice > 0 ? product.salePrice : product.price)
          .toString();
    } else {
      for (var variation in product.productVariation!) {
        double priceToConsider = variation.salePrice > 0.0
            ? variation.salePrice
            : variation.price;
        if (priceToConsider < smallesPrice) {
          smallesPrice = priceToConsider;
        }
        if (priceToConsider > largesPrice) {
          largesPrice = priceToConsider;
        }
      }
      if (smallesPrice.isEqual(largesPrice)) {
        return largesPrice.toString();
      } else {
        return "$smallesPrice - \$$largesPrice";
      }
    }
  }

  String? calculateSalePercentage(double originalPrice, double? salePrice) {
    if (salePrice == null || salePrice <= 0.0) return null;
    if (originalPrice <= 0) return null;
    double percentage = (originalPrice - salePrice) / originalPrice * 100;
    return percentage.toStringAsFixed(0);
  }

  String getProductStockStatus(int stock) {
    return stock > 0 ? "In Stock" : "Out of Stock";
  }
}
