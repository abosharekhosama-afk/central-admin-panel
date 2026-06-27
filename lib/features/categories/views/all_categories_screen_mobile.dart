import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/core/common/widgets/shimmers/category_card_shimmer.dart';
import 'package:admin_store_app/features/categories/controllers/category_controller.dart';
import 'package:admin_store_app/features/categories/views/add_category_screen_mobile%20.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class AllCategoriesScreenMobile extends StatelessWidget {
  const AllCategoriesScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CategoryController());

    return Scaffold(
      //backgroundColor: const Color(0xFFF5F7FA), // خلفية هادئة
      appBar: TAppBar(
        title: const Text(
          "إدارة التصنيفات",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => controller.fetchCategories(),
            icon: const Icon(Iconsax.refresh, color: TColors.primary),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(
          () => const AddCategoryScreenMobile(),
          /*transition: Transition
              .rightToLeftWithFade, // انتقال من اليمين لليسار مع تلاشي
          duration: const Duration(milliseconds: 500), // مدة الانتقال
          curve: Curves.easeInOut,*/
          // نعومة الحركة
        ),
        label: const Text("إضافة تصنيف"),
        icon: const Icon(Iconsax.add),
        backgroundColor: TColors.primary,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 8, // عرض 8 بطاقات شيمر أثناء التحميل
            itemBuilder: (_, __) => const TCategoryCardShimmer(),
          );
        }
        if (controller.allCategories.isEmpty)
          return const Center(child: Text("لا توجد تصنيفات حالياً"));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.allCategories.length,
          itemBuilder: (context, index) {
            final category = controller.allCategories[index];

            return TDelayedFadeIn(
              delayInMilliseconds:
                  300 + (index * 100), // نفس منطق التأخير الخاص بك
              // تأخير تصاعدي لكل عنصر
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Slidable(
                  // إمكانيات السحب (يمين ويسار)
                  startActionPane: ActionPane(
                    motion: const ScrollMotion(), // أو DrawerMotion حسب الرغبة
                    extentRatio:
                        0.5, // نزيد النسبة لكي يتسع لزرين (كل زر سيأخذ 0.25)
                    children: [
                      // زر التعديل
                      SlidableAction(
                        onPressed: (context) =>
                            _showEditBottomSheet(context, category, controller),
                        backgroundColor: TColors.primary,
                        foregroundColor: Colors.white,
                        icon: Iconsax.edit,
                        label: 'تعديل',
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(15),
                          bottomRight: Radius.circular(15),
                        ),
                      ),

                      // زر الحذف بجانبه مباشرة
                      SlidableAction(
                        onPressed: (context) =>
                            _confirmDelete(context, category, controller),
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        icon: Iconsax.trash,
                        label: 'حذف',
                        // لا نضع BorderRadius هنا لكي يلتصق بالزر السابق، أو نضعه حسب التصميم
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: TRoundedImage(
                            imageType: ImageType.network,
                            image: category.image,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      title: Text(
                        category.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            if (category.isFeatured)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: const Text(
                                  "مميز ✨",
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 8),
                            Text(
                              category.parentId.isEmpty
                                  ? "تصنيف رئيسي"
                                  : "تصنيف فرعي",
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      trailing: const Icon(
                        Iconsax.arrow_left_2,
                        size: 18,
                        color: Colors.grey,
                      ), // للإشارة إلى إمكانية السحب
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  // --- نافذة التعديل السريع الحديثة ---
  void _showEditBottomSheet(BuildContext context, category, controller) {
    // تعبئة البيانات الحالية في الكونترولر
    controller.name.text = category.name;
    controller.isFeatured.value = category.isFeatured;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "تعديل سريع للتصنيف",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller.name,
              decoration: InputDecoration(
                labelText: "اسم التصنيف",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Obx(
              () => CheckboxListTile(
                title: const Text("تصنيف مميز (Featured)"),
                value: controller.isFeatured.value,
                onChanged: (val) => controller.isFeatured.value = val!,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => controller.updateCategory(category.id),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  "حفظ التغييرات",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, category, controller) {
    Get.defaultDialog(
      title: "حذف التصنيف",
      middleText:
          "هل أنت متأكد من حذف '${category.name}'؟ لا يمكن التراجع عن هذه العملية.",
      textConfirm: "حذف الآن",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back(); // إغلاق الديالوج
        controller.deleteCategory(
          category.id,
        ); // استدعاء دالة الحذف في الكنترولر
      },
    );
  }
}


















/*
class AllCategoriesScreenMobile extends StatelessWidget {
  const AllCategoriesScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CategoryController());

    return Scaffold(
      appBar: AppBar(title: const Text("إدارة التصنيفات")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddCategoryScreenMobile()),
        child: const Icon(Iconsax.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // جدول البيانات الاحترافي
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text("الصورة")),
                    DataColumn(label: Text("الاسم")),
                    // DataColumn(label: Text("رئيسي؟")),
                    DataColumn(label: Text("Featured")),
                    DataColumn(label: Text("إجراءات")),
                  ],
                  rows: controller.allCategories.map((category) {
                    return DataRow(
                      cells: [
                        DataCell(
                          CircleAvatar(
                            backgroundImage: NetworkImage(category.image),
                          ),
                        ),
                        DataCell(Text(category.name)),
                        /*DataCell(
                          Text(category.parentId.isEmpty ? "نعم" : "فرعي"),
                        ),*/
                        DataCell(
                          Icon(
                            category.isFeatured
                                ? Iconsax.verify5
                                : Iconsax.forbidden_2,
                            color: category.isFeatured
                                ? Colors.blue
                                : Colors.grey,
                          ),
                        ),
                        DataCell(
                          IconButton(
                            icon: const Icon(Iconsax.edit),
                            onPressed: () {},
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
*/