import 'package:admin_store_app/core/common/widgets/anim/base_screen.dart';
import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/features/stores/controllers/store_controller.dart';
import 'package:admin_store_app/features/stores/models/user_stor_model.dart';
import 'package:admin_store_app/routes/routes.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class StoreDetailScreen extends StatelessWidget {
  final StoreModel storeFromList;
  const StoreDetailScreen({super.key, required this.storeFromList});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StoreController());
    controller.storeModel.value = storeFromList;

    final store = controller.storeModel.value;

    return Scaffold(
      backgroundColor: Colors.grey.shade50, // خلفية فاتحة لإبراز البطاقات
      body: CustomScrollView(
        slivers: [
          // 1. الهيدر التفاعلي (ينكمش عند التمرير)
          _buildSliverAppBar(context, store),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 70),

                  // 1. الاسم والإدارة
                  _buildStoreHeader(context, store),
                  const SizedBox(height: 24),

                  // 2. الهوية والتواصل (الوصف، ID، الهاتف، البريد)
                  _buildStoreIdentityCard(context, store, controller),
                  const SizedBox(height: 20),

                  // 3. مركز الإدارة (الحالة والعمولة)
                  _buildManagementHub(context, store, controller),
                  const SizedBox(height: 20),

                  // 4. المحفظة المالية
                  _buildModernWallet(context, store),
                  const SizedBox(height: 24),

                  // 5. الإحصائيات السريعة
                  _buildQuickStats(store),
                  const SizedBox(height: 24),

                  // 6. التوثيق والإجراءات
                  _buildVerificationSection(store, controller, context),
                  const SizedBox(height: 16),
                  _buildActionCards(context, store),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          /*
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 70), // مساحة لصورة البروفايل العائمة
                  // 2. معلومات المتجر الأساسية
                  Center(
                    child: Column(
                      children: [
                        Text(
                          store.storName,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "بإدارة: ${store.fullName}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildStoreIdentityCard(context, store, controller),
      
                  const SizedBox(height: 24),
      
                  // 3. المحفظة (التصميم الجديد)
                  _buildPremiumWallet(context, store),
      
                  const SizedBox(height: 24),
      
                  // 3. محفظة الأرباح العصرية (Modern Wallet)
                  _buildModernWallet(context, store),
      
                  const SizedBox(height: 24),
      
                  // 4. الإحصائيات السريعة (Stats)
                  _buildQuickStats(),
      
                  const SizedBox(height: 24),
      
                  // 5. قسم التوثيق (Verification)
                  _buildVerificationSection(store, controller, context),
      
                  const SizedBox(height: 24),
      
                  // 6. قسم المنتجات والإجراءات
                  Text(
                    "إدارة المتجر",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildActionCards(context),
      
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        */
        ],
      ),
    );
  }

  // --- مكونات الواجهة ---

  Widget _buildStoreHeader(BuildContext context, StoreModel store) {
    return Center(
      child: Column(
        children: [
          // اسم المتجر بخط عريض وكبير
          Text(
            store.storName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),

          // حاوية صغيرة لاسم المدير لتعطي مظهراً منظماً (Badge Style)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: TColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Iconsax.user, size: 14, color: TColors.primary),
                const SizedBox(width: 6),
                Text(
                  "بإدارة: ${store.fullName}",
                  style: const TextStyle(
                    color: TColors.primary,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, StoreModel store) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: TColors.eggshell,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            // بانر المتجر
            Positioned.fill(
              child: TRoundedImage(
                imageType: ImageType.network,
                image: store.storeBanner,
                fit: BoxFit.cover,
              ),
            ),
            // تدرج لوني لتوضيح الأيقونات العلوية
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.4), Colors.transparent],
                  ),
                ),
              ),
            ),
            // صورة البروفايل العائمة
            Positioned(
              bottom: -50,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 55,
                    backgroundImage: NetworkImage(store.profilePicture),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernWallet(BuildContext context, StoreModel store) {
    return GestureDetector(
      onTap: () => showTransferBottomSheet(
        context,
        store,
        StoreController.instance,
      ), // استدعاء البوتم شيت
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [TColors.black, TColors.borderDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: TColors.black.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: TColors.borderDark.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "الرصيد المتاح للسحب (اضغط للتحويل)",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                Icon(Iconsax.wallet_3, color: Colors.white70, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "\$${store.wallet.availableBalance ?? 0.0}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),
            Divider(color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _walletSubItem(
                  "المعلق",
                  "\$${store.wallet.pendingBalance ?? 0.0}",
                ),
                _walletSubItem(
                  "المسحوب",
                  "\$${store.wallet.withdrawnAmount ?? 0.0}",
                ),
                _walletSubItem(
                  "الإجمالي",
                  "\$${store.wallet.totalEarnings ?? 0.0}",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _walletSubItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(StoreModel store) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            "المبيعات",
            "\$${store.totalSales}",
            Iconsax.graph,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            "العمولة",
            "${store.commissionRate}%",
            Iconsax.percentage_square,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            "التقييم",
            store.rating.toString(),
            Iconsax.star1,
            Colors.amber,
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildVerificationSection(
    StoreModel store,
    StoreController controller,
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _infoTile(Iconsax.bank, "الحساب البنكي", store.banckAcountNumber),
          const Divider(height: 20),
          _infoTile(Iconsax.location, "الموقع", store.fullAddress),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: Obx(
              () => ElevatedButton(
                onPressed: controller.isVerificationLoading.value
                    ? null
                    : () => controller.toggleVerification(store),
                style: ElevatedButton.styleFrom(
                  backgroundColor: store.isVerified
                      ? Colors.red.shade50
                      : Colors.blue.shade600,
                  foregroundColor: store.isVerified ? Colors.red : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: controller.isVerificationLoading.value
                    ? const CircularProgressIndicator()
                    : Text(
                        store.isVerified
                            ? "إلغاء التوثيق"
                            : "توثيق المتجر الآن",
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
            Text(subtitle, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCards(BuildContext context, StoreModel store) {
    return Column(
      children: [
        _actionTile(
          "عرض جميع المنتجات",
          "مشاهدة وتعديل منتجات هذا المتجر",
          Iconsax.box,
          Colors.purple,
          () => Get.toNamed(
            TRoutes.productScreen,
            arguments: {'StoreId': store.storeId},
          ), // استبدلها بصفحتك
        ),
        const SizedBox(height: 12),
        _actionTile(
          "سجل الطلبات",
          "متابعة عمليات الشراء والطلبات المكتملة",
          Iconsax.document_text,
          Colors.blue,
          () => Get.toNamed(
            TRoutes.orderTap,
            arguments: {'StoreId': store.storeId},
          ), // استبدلها بصفحتك
        ),
        const SizedBox(height: 12),
        _actionTile(
          "سجل المعاملات المالية",
          "متابعة المعاملات المالية والطلبات سحب الرصيد",
          Iconsax.transaction_minus,
          Colors.green,
          () => Get.toNamed(
            TRoutes.walletScreen,
            arguments: {'StoreId': store.storeId},
          ), // استبدلها بصفحتك
        ),
      ],
    );
  }

  Widget _actionTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      tileColor: Colors.white,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Iconsax.arrow_left_2, size: 18),
    );
  }

  void showTransferBottomSheet(
    BuildContext context,
    StoreModel store,
    StoreController controller,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
              "تحويل رصيد للتاجر",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "الرصيد المتاح: \$${store.wallet.availableBalance}",
              style: const TextStyle(color: TColors.primary),
            ),
            const SizedBox(height: 25),

            TextField(
              controller: controller.transferAmountController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: "0.00",
                prefixIcon: const Icon(Iconsax.money_send),
                suffixText: "\$",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () => controller.transferFundsToStore(store),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  backgroundColor: TColors.primary,
                ),
                child: const Text(
                  "تأكيد التحويل الآن",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreIdentityCard(
    BuildContext context,
    StoreModel store,
    StoreController controller,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "معرف المتجر: #${store.storeId.substring(0, 8)}",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              IconButton(
                icon: const Icon(
                  Iconsax.copy,
                  size: 18,
                  color: TColors.primary,
                ),
                onPressed: () => controller.copyToClipboard(store.storeId),
              ),
            ],
          ),
          const Divider(),
          Text(
            store.storeDescription ?? "لا يوجد وصف للمتجر",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _infoTile(Iconsax.call, "رقم الهاتف", store.phoneNumber),
          const SizedBox(height: 8),
          _infoTile(Iconsax.sms, "البريد الإلكتروني", store.email),
        ],
      ),
    );
  }

  Widget _buildPremiumWallet(BuildContext context, StoreModel store) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [const Color(0xFF1e1e2d), Colors.blueGrey.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "إجمالي الرصيد",
                    style: TextStyle(color: Colors.white60),
                  ),
                  Text(
                    "المحفظة الإلكترونية",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Iconsax.wallet_check,
                  color: Colors.amber,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "\$${store.wallet.availableBalance}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => showTransferBottomSheet(
                    context,
                    store,
                    StoreController.instance,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TColors.primary,
                    side: BorderSide.none,
                  ),
                  child: const Text("تحويل أموال"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCommissionBottomSheet(
    BuildContext context,
    StoreModel store,
    StoreController controller,
  ) {
    controller.commissionController.text = store.commissionRate.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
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
              "تعديل نسبة العمولة",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller.commissionController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixIcon: const Icon(Iconsax.percentage_square),
                hintText: "أدخل النسبة الجديدة",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => controller.updateCommission(store.storeId),
                child: const Text("حفظ التغييرات"),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /* Widget _buildAccountStatusSection(
    StoreModel store,
    StoreController controller,
  ) {
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      leading: Icon(
        Iconsax.user_tick,
        color: store.storeStatus == StoreStatus.active
            ? Colors.green
            : Colors.red,
      ),
      title: const Text("حالة الحساب"),
      subtitle: Text(
        store.storeStatus == StoreStatus.active
            ? "الحساب نشط حالياً"
            : "الحساب معطل",
      ),
      trailing: Switch(
        value: store.storeStatus == StoreStatus.active,
        onChanged: (value) => controller.updateStoreStatus(store, ),
        activeColor: TColors.primary,
      ),
    );
  }*/

  void _showStatusBottomSheet(
    BuildContext context,
    StoreModel store,
    StoreController controller,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "تغيير حالة المتجر",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _statusOption(
              context,
              "نشط (Active)",
              "المتجر يظهر للعملاء بشكل طبيعي",
              StoreStatus.active,
              Colors.green,
              controller,
              store,
            ),
            _statusOption(
              context,
              "معلق (Pending)",
              "المتجر قيد المراجعة حالياً",
              StoreStatus.pending,
              Colors.amber,
              controller,
              store,
            ),
            _statusOption(
              context,
              "محظور (Suspended)",
              "تعطيل وصول المتجر للنظام",
              StoreStatus.suspended,
              Colors.red,
              controller,
              store,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusOption(
    BuildContext context,
    String title,
    String sub,
    StoreStatus status,
    Color color,
    StoreController controller,
    StoreModel store,
  ) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(sub),
      onTap: () => controller.updateStoreStatus(store.storeId, status),
      trailing: store.storeStatus == status
          ? Icon(Icons.check_circle, color: color)
          : null,
    );
  }

  Widget _buildManagementHub(
    BuildContext context,
    StoreModel store,
    StoreController controller,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          // اختيار الحالة (Status Picker)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _getStatusIcon(store.storeStatus),
            title: const Text(
              "حالة الحساب",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: const Icon(Iconsax.arrow_right_3, size: 18),
            onTap: () => _showStatusBottomSheet(context, store, controller),
          ),
          const Divider(),
          // تعديل العمولة (Commission)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Iconsax.percentage_square,
              color: Colors.orange,
            ),
            title: const Text(
              "نسبة العمولة",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("${store.commissionRate}% حالياً"),
            trailing: const Icon(Iconsax.edit, size: 18),
            onTap: () => _showCommissionBottomSheet(context, store, controller),
          ),
        ],
      ),
    );
  }

  // دالة مساعدة لجلب الأيقونة واللون بناءً على الـ Enum
  Widget _getStatusIcon(StoreStatus status) {
    switch (status) {
      case StoreStatus.active:
        return const Icon(Iconsax.tick_circle, color: Colors.green);
      case StoreStatus.suspended:
        return const Icon(Iconsax.info_circle, color: Colors.red);
      case StoreStatus.pending:
        return const Icon(Iconsax.timer_1, color: Colors.amber);
    }
  }
}

















/*
class StoreDetailScreen extends StatelessWidget {
  final StoreModel store;
  const StoreDetailScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // الهيدر الاحترافي (بانر + صورة شخصية)
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // بانر المتجر
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(store.storeBanner),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // الصورة الشخصية للمدير
                Positioned(
                  top: 150,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(store.profilePicture),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),

            // معلومات التاجر
            Text(
              store.storName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              "بإدارة: ${store.fullName}",
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const Divider(height: 40),

            // البيانات المالية السريعة
            _buildFinancialOverview(store),

            const SizedBox(height: 20),

            // تبويبات المنتجات (عادية / مرفوضة)
            DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: "كل المنتجات"),
                      Tab(text: "منتجات مرفوضة"),
                    ],
                    labelColor: Colors.blue,
                  ),
                  SizedBox(
                    height: 400,
                    child: TabBarView(
                      children: [
                        //_buildProductGrid(store.storeId, isRejected: false),
                        //_buildProductGrid(store.storeId, isRejected: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialOverview(StoreModel store) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatCard("المبيعات", "\$${store.totalSales}", Colors.blue),
        _buildStatCard("العمولة", "${store.commissionRate}%", Colors.orange),
        _buildStatCard("التقييم", "⭐ ${store.rating}", Colors.amber),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildWalletCard(StoreController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4B68FF), Color(0xFF0023D9)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "إجمالي الأرباح المتاحة للسحب",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 10),
          Obx(
            () => Text(
              "\$${controller.storeWallet.value.availableBalance}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildWalletSubStat(
                "معلق",
                "\$${controller.storeWallet.value.pendingBalance}",
              ),
              _buildWalletSubStat(
                "تم سحبه",
                "\$${controller.storeWallet.value.withdrawnAmount}",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalletSubStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // العنوان الصغير (مثلاً: معلق)
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        // القيمة المالية (مثلاً: $500)
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationSection(
    StoreModel store,
    StoreController controller,
    BuildContext context,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Iconsax.verify, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  "مراجعة بيانات التوثيق",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // عرض رقم الحساب البنكي
            _buildInfoRow(
              Iconsax.bank,
              "رقم الحساب البنكي",
              store.banckAcountNumber,
            ),
            const Divider(height: 24),

            // عرض العنوان التفصيلي
            _buildInfoRow(
              Iconsax.location,
              "العنوان بالكامل",
              store.fullAddress,
            ),
            const Divider(height: 24),

            // حالة التوثيق الحالية وزر الإجراء
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "حالة الحساب",
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      store.isVerified ? "موثق ومؤكد" : "غير موثق حالياً",
                      style: TextStyle(
                        color: store.isVerified ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Obx(
                  () => ElevatedButton(
                    onPressed: controller.isVerificationLoading.value
                        ? null
                        : () => controller.toggleVerification(store),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: store.isVerified
                          ? Colors.red.shade50
                          : Colors.blue.shade50,
                      foregroundColor: store.isVerified
                          ? Colors.red
                          : Colors.blue,
                      elevation: 0,
                    ),
                    child: controller.isVerificationLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(store.isVerified ? "سحب التوثيق" : "توثيق الآن"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // دالة مساعدة لعرض صفوف المعلومات
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
*/