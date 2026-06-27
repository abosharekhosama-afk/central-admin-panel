import 'package:admin_store_app/data/services/image_service.dart';
import 'package:admin_store_app/features/banners/models/banner_model.dart';
import 'package:admin_store_app/utils/popups/full_screen_loader.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:admin_store_app/utils/popups/loaders.dart';

class BannerController extends GetxController {
  static BannerController get instance => Get.find();
  final _db = FirebaseFirestore.instance;
  // Variables
  final isLoading = false.obs;
  final isUploading = false.obs;
  final Rx<XFile?> selectedImage = Rx<XFile?>(null);
  final isActive = true.obs;
  final targetScreen = ''.obs;

  // قوائم لمراقبة البيانات
  RxList<BannerModel> allBanners = <BannerModel>[].obs;
  RxList<BannerModel> featuredBanners = <BannerModel>[].obs;
  RxList<BannerModel> regularBanners = <BannerModel>[].obs;

  @override
  void onInit() {
    fetchBanners();
    super.onInit();
  }

  // جلب البانرات مع التحديث التلقائي (Stream)
  void fetchBanners() {
    isLoading.value = true;
    _db.collection("Banners").snapshots().listen((snapshot) {
      allBanners.assignAll(
        snapshot.docs.map((doc) => BannerModel.fromsnapshot(doc)).toList(),
      );

      // تقسيم القوائم برمجياً (Filtering)
      featuredBanners.assignAll(
        allBanners.where((b) => b.acttive == true).toList(),
      );
      regularBanners.assignAll(
        allBanners.where((b) => b.acttive == false).toList(),
      );

      isLoading.value = false;
    });
  }

  /// اختيار صورة البانر
  Future<void> pickBannerImage() async {
    final image = await TImageService.pickImage();
    if (image != null) {
      selectedImage.value = image;
    }
  }

  /// رفع وإضافة البانر
  Future<void> addBanner() async {
    try {
      if (selectedImage.value == null) {
        TLoaders.warningSnackBar(
          title: 'صورة مفقودة',
          message: 'يرجى اختيار صورة للبانر أولاً',
        );
        return;
      }

      isUploading.value = true;

      // 1. رفع الصورة إلى المجلد المخصص
      final imageUrl = await TImageService.uploadImage(
        'Banners/',
        selectedImage.value!,
      );

      // 2. إنشاء المودل
      final newBanner = BannerModel(
        id: "",
        imageUrl: imageUrl,
        targetScreen: targetScreen.value,
        acttive: isActive.value,
      );

      // 3. الحفظ في Firestore
      await _db.collection("Banners").add(newBanner.toJson());

      // 4. نجاح
      TLoaders.successSnackBar(
        title: 'تم بنجاح',
        message: 'تمت إضافة البانر بنجاح إلى المتجر',
      );
      resetFields();
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ', message: e.toString());
    } finally {
      isUploading.value = false;
    }
  }

  void resetFields() {
    selectedImage.value = null;
    targetScreen.value = '';
    isActive.value = true;
  }

  /// --- دالة تبديل حالة البانر (إظهار / إخفاء) ---
  Future<void> toggleBannerStatus(String id, bool newStatus) async {
    try {
      // تحديث الحالة في قاعدة البيانات فوراً
      await _db.collection('Banners').doc(id).update({'Acttive': newStatus});

      // تحديث القائمة المحلية في الـ UI دون الحاجة لإعادة التحميل من السيرفر
      int index = allBanners.indexWhere((b) => b.id == id);
      if (index != -1) {
        allBanners[index].acttive = newStatus;
        allBanners.refresh(); // لإجبار Obx على التحديث
      }

      TLoaders.successSnackBar(
        title: 'تم التحديث',
        message: 'تم تغيير حالة ظهور البانر بنجاح',
      );
    } catch (e) {
      TLoaders.errorSnackBar(title: 'خطأ في التحديث', message: e.toString());
    }
  }

  /// --- دالة حذف البانر نهائياً ---
  Future<void> deleteBanner(BannerModel banner) async {
    try {
      // 1. إظهار لودر التحميل
      TFullScreenLoader.openLoadingDialog(
        "جاري حذف البانر...",
        "يرجى الانتظار",
      );

      // 2. حذف الصورة من Firebase Storage أولاً لتوفير المساحة
      if (banner.imageUrl.isNotEmpty) {
        try {
          final storageRef = FirebaseStorage.instance.refFromURL(
            banner.imageUrl,
          );
          await storageRef.delete();
        } catch (e) {
          print(
            "Storage Error: قد تكون الصورة محذوفة مسبقاً أو الرابط غير صالح",
          );
        }
      }

      // 3. حذف المستند من Firestore
      await _db.collection('Banners').doc(banner.id).delete();

      // 4. تحديث القائمة محلياً
      allBanners.removeWhere((b) => b.id == banner.id);
      allBanners.refresh();

      // 5. إغلاق اللودر وإرسال رسالة نجاح
      TFullScreenLoader.stopLoading();
      TLoaders.successSnackBar(
        title: 'تم الحذف',
        message: 'تم إزالة البانر وصورته بنجاح',
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(
        title: 'عذراً',
        message: 'حدث خطأ أثناء الحذف: ${e.toString()}',
      );
    }
  }
}
