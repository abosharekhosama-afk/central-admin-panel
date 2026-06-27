import 'package:admin_store_app/features/addresses/controller/admin_shipping_controller.dart';
import 'package:admin_store_app/features/orders/models/store_orders_model.dart';
import 'package:admin_store_app/features/stores/models/address_model.dart';
import 'package:admin_store_app/features/stores/models/user_stor_model.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReadyStoresController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  var isLoading = false.obs; // ابدأ بـ false لتجنب تعليق الواجهة
  var allReadyStores = <Map<String, dynamic>>[].obs;

  // --- البيانات الجغرافية المعتمدة ---
  final RxMap<String, Map<String, Map<String, dynamic>>> addressData = Get.put(
    AdminShippingController(),
  ).palestineAddressData;

  // القائمة التي يتم عرضها في الواجهة (المفلترة)
  var filteredStores = <Map<String, dynamic>>[].obs;

  // متغيرات الفلترة والبحث
  RxString selectedCity = "غزة".obs; // المحافظة (Country في الموديل)
  RxString selectedDistrict = "الكل".obs; // المنطقة (City في الموديل)
  RxString searchQuery = "".obs;

  // 💡 الحل هنا: معالجة قائمة المدن داخل الكنترولر وحمايتها كـ Getter جاهز ومستقر للـ UI
  List<String> get currentDistrictCities {
    final currentGov = selectedCity.value;
    if (addressData.containsKey(currentGov)) {
      return ["الكل", ...addressData[currentGov]!.keys];
    }
    return ["الكل"];
  }

  @override
  void onInit() {
    debugPrint("START: ReadyStoresController initialized");
    super.onInit();
    fetchReadyStores();

    // 🌟 إضافة selectedDistrict هنا لكي تعمل الفلترة فور الضغط على التابات
    everAll([
      allReadyStores,
      selectedCity,
      selectedDistrict,
    ], (_) => filterStores());
  }

  Future<void> fetchReadyStores() async {
    try {
      isLoading.value = true;
      debugPrint("FETCH: Starting stream from Firestore...");

      _db
          .collection(StoreOrdersModel.getOrderCollectionName)
          .where(
            StoreOrdersModel.getStatus,
            isEqualTo: OrderStatus.readyForPickup.name,
          )
          .snapshots()
          .listen(
            (snapshot) async {
              debugPrint("DATA: Received ${snapshot.docs.length} orders");

              Map<String, Map<String, dynamic>> storesMap = {};

              for (var doc in snapshot.docs) {
                try {
                  // فحص يدوي سريع للبيانات قبل تحويلها للموديل لتجنب الانهيار
                  final data = doc.data();
                  final String storeId =
                      data[StoreOrdersModel.getStoreId] ?? '';

                  if (storeId.isEmpty) continue;

                  if (storesMap.containsKey(storeId)) {
                    storesMap[storeId]!['ordersCount'] += 1;
                  } else {
                    // جلب بيانات المتجر
                    final storeDoc = await _db
                        .collection(StoreModel.getStoreCollectionName)
                        .doc(storeId)
                        .get();
                    if (storeDoc.exists) {
                      final sData = storeDoc.data()!;
                      storesMap[storeId] = {
                        StoreModel.getStoreId: storeId,
                        StoreModel.getStorName:
                            sData[StoreModel.getStorName] ?? 'بدون اسم',
                        StoreModel.getAddressModel:
                            sData[StoreModel.getAddressModel] ?? 'بدون عنوان',
                        "ordersCount": 1,
                      };
                    }
                  }
                } catch (innerError) {
                  debugPrint("ERROR in inner loop: $innerError");
                }
              }

              allReadyStores.assignAll(storesMap.values.toList());
              isLoading.value = false;
              debugPrint("SUCCESS: Displaying ${allReadyStores.length} stores");
            },
            onError: (err) {
              debugPrint("STREAM ERROR: $err");
              isLoading.value = false;
            },
          );
    } catch (e) {
      debugPrint("GLOBAL ERROR: $e");
      isLoading.value = false;
    }
  }

  // 🌟 تصحيح منطق الفلترة المزدوجة الذكية
  void filterStores() {
    var tempStores = allReadyStores.where((store) {
      if (store[StoreModel.getAddressModel] == null ||
          store[StoreModel.getAddressModel] == 'بدون عنوان') {
        return false;
      }

      final address = AddressModel.fromMap(store[StoreModel.getAddressModel]);
      // فلترة المحافظة (مثل: غزة، الشمال، الوسطى...)
      bool matchesGov =
          (selectedDistrict.value == "الكل") ||
          (address.district == selectedDistrict.value);

      // فلترة المدينة/المنطقة (التابات الأفقي) مع معالجة حالة "الكل" بشكل صحيح برمجياً
      bool matchesDistrict =
          (selectedCity.value == "الكل") ||
          (address.city == selectedCity.value);

      return matchesGov && matchesDistrict;
    }).toList();

    for (int i = 0; i < tempStores.length; i++) {
      print("order : ${tempStores[i]['ordersCount']}");
    }
    // ترتيب المتاجر حسب عدد الطلبات المجهزة (الأعلى أولاً)
    tempStores.sort((a, b) => b['ordersCount'].compareTo(a['ordersCount']));

    filteredStores.assignAll(tempStores);
  }

  void updateCity(String city) {
    selectedCity.value = city;
    selectedDistrict.value =
        "الكل"; // إعادة التابات للوضع الافتراضي عند تغيير المحافظة
  }

  void updateDistrict(String district) {
    selectedDistrict.value = district;
  }
}










/*
class ReadyStoresController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  var isLoading = true.obs;
  var readyStores = <Map<String, dynamic>>[].obs;

  final Map<String, StoreModel> _cachedStores = {};

  @override
  void onInit() {
    super.onInit();
    debugPrint("onInit : ");
    fetchReadyStores();
    debugPrint("onInit : ");
  }

  void fetchReadyStores() {
    debugPrint("Store : ");
    _db
        .collection(StoreOrdersModel.getOrderCollectionName)
        .where(StoreOrdersModel.getStatus, isEqualTo: "readyForPickup")
        .snapshots()
        .listen((snapshot) async {
          Map<String, Map<String, dynamic>> storesMap = {};

          for (var doc in snapshot.docs) {
            final order = StoreOrdersModel.fromSnapshot(doc);
            final String storeId = order.storeId;
            debugPrint("Store : ${storeId}");
            if (storesMap.containsKey(storeId)) {
              storesMap[storeId]!['ordersCount'] =
                  (storesMap[storeId]!['ordersCount'] ?? 0) + 1;
              debugPrint("Store : ${storeId}");
            } else {
              debugPrint("Store : ${storeId}");
              StoreModel? store;
              if (_cachedStores.containsKey(storeId)) {
                store = _cachedStores[storeId];
                debugPrint("Store : ${storeId}");
              } else {
                // تأكد أن getStoreCollectionName يعود بـ "Stores"
                final storeDoc = await _db
                    .collection("Stores")
                    .doc(storeId)
                    .get();
                debugPrint("Store : ${storeId}");
                if (storeDoc.exists) {
                  store = StoreModel.fromSnapshot(storeDoc);
                  _cachedStores[storeId] = store;
                }
                debugPrint("Store : ${storeId}");
              }

              if (store != null) {
                debugPrint("Store : ${storeId}");
                // هنا التعديل الجوهري: نستخدم نفس الـ Getters الموجودة في الموديل
                storesMap[storeId] = {
                  StoreModel.getStoreId: storeId,
                  StoreModel.getStorName:
                      store.storName, // تأكد أن الموديل به storName
                  // هنا قمنا بتخزين نص العنوان ليعرضه الـ Subtitle
                  StoreModel.getAddressModel:
                      "${store.addressModel?.city ?? ''} - ${store.addressModel?.district ?? ''}",
                  'ordersCount': 1,
                };
              }
            }
          }

          var sortedList = storesMap.values.toList();
          sortedList.sort(
            (a, b) => (b['ordersCount'] ?? 0).compareTo(a['ordersCount'] ?? 0),
          );

          readyStores.assignAll(sortedList);
          isLoading.value = false;
        });
  }
}
*/




/*
class ReadyStoresController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  var isLoading = true.obs;
  var readyStores = <Map<String, dynamic>>[].obs;

  // لتجنب تكرار جلب بيانات المتجر نفسه
  final Map<String, Map<String, dynamic>> _cachedStoreInfo = {};

  @override
  void onInit() {
    super.onInit();
    fetchReadyStores();
  }

  void fetchReadyStores() {
    _db
        .collection(StoreOrdersModel.getOrderCollectionName)
        .where(
          StoreOrdersModel.getStatus,
          isEqualTo: "readyForPickup",
        ) // تأكد من مطابقة النص تماماً
        .snapshots()
        .listen((snapshot) async {
          Map<String, Map<String, dynamic>> storesMap = {};

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final String storeId =
                data['StoreId'] ?? ''; // الحقل في الصورة يبدأ بـ S كبيرة

            if (storeId.isEmpty) continue;

            if (storesMap.containsKey(storeId)) {
              storesMap[storeId]!['ordersCount'] += 1;
            } else {
              // جلب بيانات المتجر
              Map<String, dynamic>? storeInfo;

              if (_cachedStoreInfo.containsKey(storeId)) {
                storeInfo = _cachedStoreInfo[storeId];
              } else {
                // ملاحظة: تأكد من اسم كولكشن المتاجر (هل هو "Stores" أم "Users"؟)
                final storeDoc = await _db
                    .collection(StoreModel.getStoreCollectionName)
                    .doc(storeId)
                    .get();
                if (storeDoc.exists) {
                  final sData = storeDoc.data()!;

                  // استخراج البيانات بناءً على بنية الـ Map التي أرسلتها
                  storeInfo = {
                    'storeId': storeId,
                    'storeName':
                        sData['storName'] ??
                        'متجر غير معروف', // لاحظ التسمية storName
                    'address': sData['addressModel'] != null
                        ? (sData['addressModel']['city'] ?? '') +
                              " - " +
                              (sData['addressModel']['district'] ?? '')
                        : 'لا يوجد عنوان',
                    'image':
                        sData['storeLogo'] ?? sData['profilePicture'] ?? '',
                  };
                  _cachedStoreInfo[storeId] = storeInfo;
                }
              }

              if (storeInfo != null) {
                // إنشاء نسخة جديدة لإضافة العداد الخاص بالشحنات الحالية
                var finalData = Map<String, dynamic>.from(storeInfo);
                finalData['ordersCount'] = 1;
                storesMap[storeId] = finalData;
              }
            }
          }

          var sortedList = storesMap.values.toList();
          sortedList.sort(
            (a, b) => b['ordersCount'].compareTo(a['ordersCount']),
          );

          readyStores.assignAll(sortedList);
          isLoading.value = false;
        });
  }
}
*/
