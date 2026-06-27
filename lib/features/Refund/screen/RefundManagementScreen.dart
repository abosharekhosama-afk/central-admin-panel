import 'package:admin_store_app/core/common/widgets/appbar/appbar.dart';
import 'package:admin_store_app/core/common/widgets/chips/TModernScrollableFilter.dart';
import 'package:admin_store_app/features/Refund/controller/RefundController.dart';
import 'package:admin_store_app/features/Refund/screen/RefundOrderCard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class RefundScreen extends StatelessWidget {
  const RefundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RefundController());

    return Scaffold(
      appBar: const TAppBar(title: Text("إدارة المستردات المرفوضة")),
      body: Column(
        children: [
          /// 1. منطقة البحث والفلترة (ثابتة في الأعلى)
          Container(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              children: [
                // حقل البحث
                TextFormField(
                  onChanged: controller.updateSearch,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.search_normal),
                    hintText: "ابحث برقم الطلب أو اسم الزبون...",
                  ),
                ),
                const SizedBox(height: TSizes.spaceBtwItems),

                // أزرار الفلترة
                /*Obx(
                  () => Row(
                    children: [
                      _buildTabButton("قيد الانتظار", "pending", controller),
                      const SizedBox(width: TSizes.sm),
                      _buildTabButton("المكتملة", "completed", controller),
                    ],
                  ),
                ),*/
                Obx(
                  () => TModernScrollableFilter<String>(
                    options: const ["pending", "completed"],
                    selectedOption: controller.selectedTab.value,
                    labelBuilder: (filter) {
                      if (filter == "pending") return "قيد الانتظار";
                      if (filter == "completed") return "المكتملة";
                      return "";
                    },
                    /*iconBuilder: (filter) {
                      if (filter == "pending")
                        return Icons.hourglass_empty_rounded;
                      if (filter == "approved")
                        return Icons.completed;
                      return Icons.check_circle_outline_rounded;
                    },*/
                    onOptionSelected: (filter) {
                      controller.changeTab(filter);
                    },
                  ),
                ),
              ],
            ),
          ),

          /// 2. القائمة (متغيرة بناءً على الفلتر)
          Expanded(
            child: Obx(
              () => StreamBuilder(
                stream: controller.getRefundRequests(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.isEmpty)
                    return const Center(child: Text("لا توجد طلبات حالياً"));
                  if (snapshot.hasError) {
                    return Center(
                      child: Text("حدث خطأ: ${snapshot.error}"),
                    ); // سيخبرك هنا إذا كان ينقصك Index
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(TSizes.defaultSpace),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (_, index) =>
                        RefundCard(data: snapshot.data![index]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(
    String title,
    String tab,
    RefundController controller,
  ) {
    bool isSelected = controller.selectedTab.value == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.changeTab(tab),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? TColors.primary : TColors.softGrey,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? TColors.primary : TColors.borderPrimary,
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? TColors.white : TColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}




/*
class RefundManagementScreen extends StatelessWidget {
  const RefundManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColors.light,
      // الـ AppBar الزجاجي الذي صممناه سابقاً
      appBar: TAppBar(
        title: Text(
          'إدارة المستردات المرفوضة',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            children: [
              /// 1. حقل البحث الحديث
              TextFormField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Iconsax.search_normal),
                  hintText: 'ابحث برقم الطلب أو اسم الزبون...',
                  fillColor: TColors.white,
                  filled: true,
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// 2. شريط الفلترة الاحترافي
              Row(
                children: [
                  _buildFilterChip("قيد الانتظار (5)", true),
                  const SizedBox(width: TSizes.sm),
                  _buildFilterChip("المكتملة", false),
                ],
              ),
              const SizedBox(height: TSizes.spaceBtwItems),

              /// 3. قائمة الطلبات
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 5, // مثال
                separatorBuilder: (_, __) =>
                    const SizedBox(height: TSizes.spaceBtwItems),
                itemBuilder: (context, index) => const RefundOrderCard(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String title, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? TColors.primary : TColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? TColors.primary : TColors.borderPrimary,
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: isSelected ? TColors.white : TColors.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
*/