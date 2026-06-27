import 'package:admin_store_app/data/repositories/shipping_repository.dart';
import 'package:admin_store_app/features/addresses/model/shipping_rate_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/image_strings.dart';
import 'package:admin_store_app/utils/popups/full_screen_loader_copy.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AdminShippingController extends GetxController {
  static AdminShippingController get instance => Get.find();

  final repository = Get.put(ShippingRepository());
  RxBool isLoading = false.obs;

  // الخريطة المحلية المتداخلة لتغذية واجهة المستخدم
  // الهيكل الداخلي المثبت الآن للشارع هو كائن من نوع ShippingRateModel بدلاً من الخريطة العشوائية العادية
  RxMap<String, Map<String, Map<String, ShippingRateModel>>>
  palestineAddressData =
      <String, Map<String, Map<String, ShippingRateModel>>>{}.obs;

  // حقول الإدخال
  final govController = TextEditingController();
  final cityController = TextEditingController();
  final streetController = TextEditingController();
  final costController = TextEditingController();
  final landmarkController = TextEditingController();

  // الاحتفاظ بالقيم القديمة لمعالجة تغيير الأسماء
  String oldGov = '';
  String oldCity = '';
  String oldStreet = '';

  RxList<String> tempLandmarks = <String>[].obs;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    loadAndBuildMap();
    super.onInit();
  }

  // 1. جلب البيانات وبناء الخريطة المتداخلة باستخدام الموديل الجديد
  Future<void> loadAndBuildMap() async {
    try {
      isLoading.value = true;
      final List<ShippingRateModel> data = await repository
          .fetchAllShippingData();

      Map<String, Map<String, Map<String, ShippingRateModel>>> tempMap = {};

      for (var model in data) {
        tempMap.putIfAbsent(model.governorate, () => {});
        tempMap[model.governorate]!.putIfAbsent(model.city, () => {});

        // نخزن كائن الـ Model بالكامل داخل العقدة الأخيرة (الشارع)
        tempMap[model.governorate]![model.city]![model.street] = model;
      }
      palestineAddressData.value = tempMap;
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ في التحميل', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // إضافة معلم مؤقت
  void addLandmark() {
    if (landmarkController.text.isNotEmpty) {
      tempLandmarks.add(landmarkController.text.trim());
      landmarkController.clear();
    }
  }

  // 2. تحديث السجل عند الضغط على "حفظ التعديلات" في البوتم شيت
  Future<void> updateShippingEntry(String oldDocId) async {
    try {
      if (!formKey.currentState!.validate()) return;

      if (double.parse(costController.text.trim()) < 0) {
        TLoaders.warningSnackBar(
          title: 'بيانات غير صحيحة',
          message: 'سعر التوصيل لا يمكن أن يكون أقل من صفر',
        );
        return;
      }

      TFullScreenLoader.openLoadingDialog(
        'جاري تحديث البيانات...',
        TImages.docerAnimation,
      );

      final String newGov = govController.text.trim();
      final String newCity = cityController.text.trim();
      final String newStreet = streetController.text.trim();
      final double newFee = double.parse(costController.text.trim());
      final List<String> newLandmarks = tempLandmarks.toList();

      // توليد الـ ID الجديد بناءً على ما أدخله الأدمن في الحقول حالياً
      final String newDocId = ShippingRateModel.generateId(
        newGov,
        newCity,
        newStreet,
      );

      // إنشاء كائن الموديل الجديد بالكامل
      final updatedModel = ShippingRateModel(
        id: newDocId,
        governorate: newGov,
        city: newCity,
        street: newStreet,
        deliveryFee: newFee,
        landmarks: newLandmarks,
        updatedAt: Timestamp.now(),
      );

      // 🛠️ الذكاء هنا: إذا قام الأدمن بتغيير الاسم (المحافظة أو المدينة أو الشارع)
      // فهذا يعني أن الـ ID تغير، وبالتالي يجب حذف المستند القديم من Firebase وإنشاء مستند جديد بالـ ID الجديد
      if (oldDocId != newDocId) {
        await repository.deleteShippingRate(oldDocId);
      }

      // رفع وتحديث البيانات في Firebase (تعمل كـ التحديث أو الإضافة)
      await repository.upsertShippingRate(updatedModel);

      // تحديث الشجرة المحلية (Local RxMap) فوراً لتنعكس على الشاشة دون الحاجة لإعادة تحميل شبكي كامل
      _updateLocalMap(updatedModel);

      TFullScreenLoader.stopLoading();
      Get.back();

      TLoaders.successSnackBar(
        title: 'تم بنجاح',
        message: 'تم تحديث بيانات $newStreet بنجاح',
      );
      _clearForm();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'فشل التحديث', message: e.toString());
    }
  }

  // 3. تحديث الخريطة المحلية بذكاء وسلاسة باستخدام الـ Model
  void _updateLocalMap(ShippingRateModel newModel) {
    // أ. إذا تغير المسار أو النصوص، نحذف العقدة القديمة تماماً لتجنب بقاء مخلفات نصوص قديمة بالشاشة
    if (oldGov != newModel.governorate ||
        oldCity != newModel.city ||
        oldStreet != newModel.street) {
      palestineAddressData[oldGov]?[oldCity]?.remove(oldStreet);

      if (palestineAddressData[oldGov]?[oldCity]?.isEmpty ?? false) {
        palestineAddressData[oldGov]?.remove(oldCity);
      }
      if (palestineAddressData[oldGov]?.isEmpty ?? false) {
        palestineAddressData.remove(oldGov);
      }
    }

    // ب. التأكد من تهيئة العقد الجديدة إذا أصبحت مسارات جديدة
    palestineAddressData.putIfAbsent(newModel.governorate, () => {});
    palestineAddressData[newModel.governorate]!.putIfAbsent(
      newModel.city,
      () => {},
    );

    // ج. وضع الموديل الجديد المحدث في مكانه الصحيح
    palestineAddressData[newModel.governorate]![newModel.city]![newModel
            .street] =
        newModel;

    // د. تحديث الـ UI بشكل فوري
    palestineAddressData.refresh();
  }

  void editEntry(
    String gov,
    String city,
    String street,
    ShippingRateModel model,
  ) {
    oldGov = gov;
    oldCity = city;
    oldStreet = street;

    govController.text = gov;
    cityController.text = city;
    streetController.text = street;
    costController.text = model.deliveryFee.toString();
    tempLandmarks.assignAll(model.landmarks);

    showEditShippingSheet(model.id);
  }

  void showEditShippingSheet(String docId) {
    final controller = AdminShippingController.instance;

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: SingleChildScrollView(
          child: Form(
            key: controller.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // مقبض السحب العلوي (Indicator)
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  "تعديل تفاصيل المنطقة",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 25),

                // القسم الأول: الموقع الجغرافي
                _buildModernSection(
                  title: "الموقع الجغرافي",
                  icon: Iconsax.location,
                  children: [
                    _buildModernField(
                      controller.govController,
                      "المحافظة",
                      Iconsax.map,
                    ),
                    const SizedBox(height: 12),
                    _buildModernField(
                      controller.cityController,
                      "المدينة/الحي",
                      Iconsax.global,
                    ),
                    const SizedBox(height: 12),
                    _buildModernField(
                      controller.streetController,
                      "الشارع",
                      Iconsax.route_square,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // القسم الثاني: التسعيرة والمعالم
                _buildModernSection(
                  title: "التسعير والمعالم",
                  icon: Iconsax.money_send,
                  children: [
                    _buildModernField(
                      controller.costController,
                      "سعر التوصيل (₪)",
                      Iconsax.wallet_3,
                      isNumber: true,
                    ),
                    const SizedBox(height: 15),

                    // حقل إضافة المعالم بشكل أنيق
                    Row(
                      children: [
                        Expanded(
                          child: _buildModernField(
                            controller.landmarkController,
                            "أضف معلم مميز",
                            Iconsax.building,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: controller.addLandmark,
                            icon: const Icon(Icons.add, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // عرض المعالم (Chips)
                    Obx(
                      () => Wrap(
                        spacing: 8,
                        children: controller.tempLandmarks
                            .map(
                              (l) => Chip(
                                label: Text(
                                  l,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onDeleted: () =>
                                    controller.tempLandmarks.remove(l),
                                deleteIconColor: Colors.redAccent,
                                backgroundColor: Colors.teal.withOpacity(0.05),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // زر الحفظ
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateShippingEntry(docId);
                      Get.back();
                    },
                    /*style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                    ),*/
                    child: const Text(
                      "حفظ التعديلات",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  // ويدجت لتصميم الحقول بشكل ناعم
  Widget _buildModernField(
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
        labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        prefixIcon: Icon(icon, size: 20, color: Colors.teal.withOpacity(0.7)),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.teal, width: 1),
        ),
      ),
    );
  }

  // ويدجت لبناء أقسام داخل البوتم شيت مع أيقونة وعنوان
  Widget _buildModernSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: TColors.primary.withValues(alpha: 0.1)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 15),
        ...children,
      ],
    );
  }

  // دالة تأكيد الحذف
  void confirmDelete(String gov, String city, String street) {
    Get.defaultDialog(
      title: "حذف المنطقة",
      middleText: "هل أنت متأكد من حذف $street من $city؟",
      textConfirm: "حذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back();
        await deleteShippingEntry(gov, city, street);
      },
    );
  }

  Future<void> deleteShippingEntry(
    String gov,
    String city,
    String street,
  ) async {
    try {
      TFullScreenLoader.openLoadingDialog(
        'جاري الحذف...',
        TImages.defaultLoaderAnimation,
      );

      // هنا تستدعي الـ Repository لحذف السجل من Firestore
      String id = "${gov}_${city}_$street";
      await repository.deleteShippingRate(id);

      await loadAndBuildMap(); // تحديث القائمة
      TFullScreenLoader.stopLoading();
      TLoaders.successSnackBar(
        title: 'تم الحذف',
        message: 'تمت إزالة المنطقة بنجاح',
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    }
  }

  // حفظ البيانات بالكامل
  Future<void> submitShippingData() async {
    try {
      if (!formKey.currentState!.validate()) return;

      TFullScreenLoader.openLoadingDialog(
        'جاري الحفظ والربط...',
        TImages.defaultLoaderAnimation,
      );

      final data = ShippingRateModel(
        id: ShippingRateModel.generateId(
          govController.text.trim(),
          cityController.text.trim(),
          streetController.text.trim(),
        ),
        governorate: govController.text.trim(),
        city: cityController.text.trim(),
        street: streetController.text.trim(),
        deliveryFee: double.parse(costController.text.trim()),
        landmarks: tempLandmarks.toList(),
      );

      await repository.upsertShippingRate(data);
      await loadAndBuildMap(); // إعادة تحديث الخريطة

      TFullScreenLoader.stopLoading();
      Get.back();
      TLoaders.successSnackBar(
        title: 'تم الحفظ',
        message: 'تم تحديث خريطة العناوين والتسعير بنجاح',
      );
      _clearForm();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    }
  }

  // (دوال confirmDelete و deleteShippingRate و showEditShippingSheet تبقى كما هي مع تحديث استدعاء الأنواع فقط)
  void _clearForm() {
    govController.clear();
    cityController.clear();
    streetController.clear();
    costController.clear();
    tempLandmarks.clear();
  }
}







/*
class AdminShippingController extends GetxController {
  static AdminShippingController get instance => Get.find();

  final repository = Get.put(ShippingRepository());
  RxBool isLoading = false.obs;

  // الخريطة المتداخلة النهائية
  RxMap<String, Map<String, Map<String, dynamic>>> palestineAddressData =
      <String, Map<String, Map<String, dynamic>>>{}.obs;

  // حقول الإدخال
  final govController = TextEditingController();
  final cityController = TextEditingController();
  final streetController = TextEditingController();
  final costController = TextEditingController();
  final landmarkController = TextEditingController();

  // لتخزين القيم القديمة قبل التعديل للمقارنة وتحديث الخريطة
  String oldGov = '';
  String oldCity = '';
  String oldStreet = '';

  RxList<String> tempLandmarks = <String>[].obs;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    loadAndBuildMap();
    super.onInit();
  }

  // جلب البيانات وبناء الخريطة المتداخلة
  Future<void> loadAndBuildMap() async {
    try {
      isLoading.value = true;
      final data = await repository.fetchAllShippingData();

      Map<String, Map<String, Map<String, dynamic>>> tempMap = {};

      for (var item in data) {
        String gov = item['governorate'];
        String city = item['city'];
        String street = item['street'];

        tempMap.putIfAbsent(gov, () => {});
        tempMap[gov]!.putIfAbsent(city, () => {});
        tempMap[gov]![city]![street] = {
          "landmarks": List<String>.from(item['landmarks']),
          "fee": item['deliveryFee'],
        };
      }
      palestineAddressData.value = tempMap;
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ في التحميل', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // إضافة معلم للقائمة المؤقتة
  void addLandmark() {
    if (landmarkController.text.isNotEmpty) {
      tempLandmarks.add(landmarkController.text.trim());
      landmarkController.clear();
    }
  }

  // حفظ البيانات بالكامل
  Future<void> submitShippingData() async {
    try {
      if (!formKey.currentState!.validate()) return;

      TFullScreenLoader.openLoadingDialog(
        'جاري الحفظ والربط...',
        TImages.defaultLoaderAnimation,
      );

      final data = {
        'governorate': govController.text.trim(),
        'city': cityController.text.trim(),
        'street': streetController.text.trim(),
        'landmarks': tempLandmarks.toList(),
        'deliveryFee': double.parse(costController.text.trim()),
      };

      await repository.upsertShippingRate(data);
      await loadAndBuildMap(); // إعادة تحديث الخريطة

      TFullScreenLoader.stopLoading();
      Get.back();
      TLoaders.successSnackBar(
        title: 'تم الحفظ',
        message: 'تم تحديث خريطة العناوين والتسعير بنجاح',
      );
      _clearForm();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    }
  }

  Future<void> updateShippingEntry(String docId) async {
    try {
      // 1. التحقق من صحة الحقول (Validation)
      if (!formKey.currentState!.validate()) return;

      // 2. التحقق من منطقية البيانات (مثلاً سعر التوصيل ليس سالباً)
      if (double.parse(costController.text.trim()) < 0) {
        TLoaders.warningSnackBar(
          title: 'بيانات غير صحيحة',
          message: 'سعر التوصيل لا يمكن أن يكون أقل من صفر',
        );
        return;
      }

      // 3. إظهار مؤشر التحميل
      TFullScreenLoader.openLoadingDialog(
        'جاري تحديث البيانات...',
        TImages.docerAnimation,
      );

      // 4. تجهيز البيانات الجديدة
      final String newGov = govController.text.trim();
      final String newCity = cityController.text.trim();
      final String newStreet = streetController.text.trim();
      final double newFee = double.parse(costController.text.trim());
      final List<String> newLandmarks = tempLandmarks.toList();

      // 5. تحديث البيانات في Firestore
      await repository.updateShippingRate(docId, {
        'gov': newGov,
        'city': newCity,
        'street': newStreet,
        'fee': newFee,
        'landmarks': newLandmarks,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 6. تحديث الخريطة المحلية (Local RxMap) بذكاء
      _updateLocalMap(newGov, newCity, newStreet, newFee, newLandmarks, docId);

      // 7. إغلاق المؤشرات والبوتم شيت
      TFullScreenLoader.stopLoading();
      Get.back();

      TLoaders.successSnackBar(
        title: 'تم بنجاح',
        message: 'تم تحديث بيانات $newStreet',
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'فشل التحديث', message: e.toString());
    }
  }

  void _updateLocalMap(
    String nGov,
    String nCity,
    String nStreet,
    double nFee,
    List<String> nLandmarks,
    String id,
  ) {
    // أ. إذا تغير أي مفتاح (المحافظة أو المدينة أو الشارع)، نحذف القيمة القديمة تماماً
    if (oldGov != nGov || oldCity != nCity || oldStreet != nStreet) {
      palestineAddressData[oldGov]?[oldCity]?.remove(oldStreet);

      // تنظيف الخريطة إذا أصبحت المدينة أو المحافظة فارغة بعد الحذف
      if (palestineAddressData[oldGov]?[oldCity]?.isEmpty ?? false) {
        palestineAddressData[oldGov]?.remove(oldCity);
      }
      if (palestineAddressData[oldGov]?.isEmpty ?? false) {
        palestineAddressData.remove(oldGov);
      }
    }

    // ب. إضافة البيانات الجديدة (أو تحديثها في حال لم تتغير المفاتيح)
    // التأكد من بناء المسار الجغرافي إذا كان جديداً
    palestineAddressData.putIfAbsent(nGov, () => {});
    palestineAddressData[nGov]!.putIfAbsent(nCity, () => {});

    // ج. وضع البيانات الجديدة
    palestineAddressData[nGov]![nCity]![nStreet] = {
      'fee': nFee,
      'landmarks': nLandmarks,
      'id': id,
    };

    // د. إجبار الواجهة على التحديث
    palestineAddressData.refresh();
  }

  void _clearForm() {
    govController.clear();
    cityController.clear();
    streetController.clear();
    costController.clear();
    tempLandmarks.clear();
  }

  // دالة لتجهيز البيانات للتعديل
  void editEntry(String gov, String city, String street, dynamic data) {
    // تخزين القيم "القديمة" للمقارنة لاحقاً عند الحفظ
    oldGov = gov;
    oldCity = city;
    oldStreet = street;
    String id = "${gov}_${city}_$street";

    // تعبئة الحقول للعرض في البوتم شيت
    govController.text = gov;
    cityController.text = city;
    streetController.text = street;
    costController.text = data['fee'].toString();
    tempLandmarks.assignAll(List<String>.from(data['landmarks']));

    showEditShippingSheet(id); // نمرر الـ ID للبوتم شيت
  }

  // دالة تأكيد الحذف
  void confirmDelete(String gov, String city, String street) {
    Get.defaultDialog(
      title: "حذف المنطقة",
      middleText: "هل أنت متأكد من حذف $street من $city؟",
      textConfirm: "حذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back();
        await deleteShippingEntry(gov, city, street);
      },
    );
  }

  Future<void> deleteShippingEntry(
    String gov,
    String city,
    String street,
  ) async {
    try {
      TFullScreenLoader.openLoadingDialog(
        'جاري الحذف...',
        TImages.defaultLoaderAnimation,
      );

      // هنا تستدعي الـ Repository لحذف السجل من Firestore
      String id = "${gov}_${city}_$street";
      await repository.deleteShippingRate(id);

      await loadAndBuildMap(); // تحديث القائمة
      TFullScreenLoader.stopLoading();
      TLoaders.successSnackBar(
        title: 'تم الحذف',
        message: 'تمت إزالة المنطقة بنجاح',
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    }
  }

  void showEditShippingSheet(String docId) {
    final controller = AdminShippingController.instance;

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: SingleChildScrollView(
          child: Form(
            key: controller.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // مقبض السحب العلوي (Indicator)
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  "تعديل تفاصيل المنطقة",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 25),

                // القسم الأول: الموقع الجغرافي
                _buildModernSection(
                  title: "الموقع الجغرافي",
                  icon: Iconsax.location,
                  children: [
                    _buildModernField(
                      controller.govController,
                      "المحافظة",
                      Iconsax.map,
                    ),
                    const SizedBox(height: 12),
                    _buildModernField(
                      controller.cityController,
                      "المدينة/الحي",
                      Iconsax.global,
                    ),
                    const SizedBox(height: 12),
                    _buildModernField(
                      controller.streetController,
                      "الشارع",
                      Iconsax.route_square,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // القسم الثاني: التسعيرة والمعالم
                _buildModernSection(
                  title: "التسعير والمعالم",
                  icon: Iconsax.money_send,
                  children: [
                    _buildModernField(
                      controller.costController,
                      "سعر التوصيل (₪)",
                      Iconsax.wallet_3,
                      isNumber: true,
                    ),
                    const SizedBox(height: 15),

                    // حقل إضافة المعالم بشكل أنيق
                    Row(
                      children: [
                        Expanded(
                          child: _buildModernField(
                            controller.landmarkController,
                            "أضف معلم مميز",
                            Iconsax.building,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: controller.addLandmark,
                            icon: const Icon(Icons.add, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // عرض المعالم (Chips)
                    Obx(
                      () => Wrap(
                        spacing: 8,
                        children: controller.tempLandmarks
                            .map(
                              (l) => Chip(
                                label: Text(
                                  l,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onDeleted: () =>
                                    controller.tempLandmarks.remove(l),
                                deleteIconColor: Colors.redAccent,
                                backgroundColor: Colors.teal.withOpacity(0.05),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // زر الحفظ
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateShippingEntry(docId);
                      Get.back();
                    },
                    /*style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                    ),*/
                    child: const Text(
                      "حفظ التعديلات",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  // ويدجت لبناء أقسام داخل البوتم شيت مع أيقونة وعنوان
  Widget _buildModernSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: TColors.primary.withValues(alpha: 0.1)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 15),
        ...children,
      ],
    );
  }

  // ويدجت لتصميم الحقول بشكل ناعم
  Widget _buildModernField(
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
        labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        prefixIcon: Icon(icon, size: 20, color: Colors.teal.withOpacity(0.7)),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.teal, width: 1),
        ),
      ),
    );
  }
}
*/