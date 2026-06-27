import 'package:admin_store_app/features/users/models/user_model.dart';
import 'package:admin_store_app/features/users/views/WalletScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class UserCard extends StatelessWidget {
  final UserModel user;
  const UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        onTap: () => _showUserDetails(context),
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 30,
          backgroundImage: NetworkImage(
            user.profilePicture,
          ), // تأكد من وجود رابط صالح
        ),
        title: Text(
          user.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(user.phoneNumber),
        trailing: IconButton(
          icon: const Icon(
            Iconsax.wallet_3,
            color: Colors.blue,
          ), // زر المعاملات المالية
          onPressed: () => Get.to(() => WalletScreen(userId: user.id)),
        ),
      ),
    );
  }

  void _showUserDetails(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SingleChildScrollView(
          child: Column(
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
              CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(user.profilePicture),
              ),
              const SizedBox(height: 15),
              Text(
                user.fullName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                "@${user.username}",
                style: const TextStyle(color: Colors.grey),
              ),
              const Divider(height: 30),

              _detailRow(Iconsax.direct, "البريد الإلكتروني", user.email),
              _detailRow(
                Iconsax.wallet,
                "رصيد المحفظة",
                "${user.walletBalance} \$",
              ),
              _detailRow(
                Iconsax.bank,
                "البنك",
                user.bankName.isEmpty ? "غير محدد" : user.bankName,
              ),
              _detailRow(
                Iconsax.card,
                "رقم الحساب",
                user.bankNoumber.isEmpty ? "لا يوجد" : user.bankNoumber,
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text("إغلاق"),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          const SizedBox(width: 15),
          Text("$label:", style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(value),
        ],
      ),
    );
  }
}
