import 'package:admin_store_app/features/addresses/model/address_model.dart';
import 'package:admin_store_app/utils/constants/colors.dart';
import 'package:admin_store_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class TSingleAddressCard extends StatelessWidget {
  const TSingleAddressCard({
    super.key,
    required this.address,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  final AddressModel address;
  final VoidCallback onTap, onDelete, onEdit;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(TSizes.md),
        decoration: BoxDecoration(
          color: address.selectedAddress
              ? TColors.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(TSizes.cardRadiusLg),
          border: Border.all(
            color: address.selectedAddress ? TColors.primary : TColors.grey,
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      address.selectedAddress
                          ? Iconsax.tick_circle5
                          : Iconsax.location,
                      color: address.selectedAddress
                          ? TColors.primary
                          : TColors.darkerGrey,
                    ),
                    const SizedBox(width: TSizes.sm),
                    Text(
                      address.name,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const SizedBox(height: TSizes.sm / 2),
                Text(
                  address.phoneNumber,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: TSizes.sm / 2),

                // عرض المعلم المميز
                Row(
                  children: [
                    const Icon(
                      Iconsax.building_3,
                      size: 16,
                      color: TColors.darkGrey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'المعلم: ${address.landmark}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),

                const Divider(),

                // عرض السعر بشكل بارز (برتقالي)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'تكلفة التوصيل:',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: TColors.secondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '${address.shippingCost} ₪',
                        style: Theme.of(context).textTheme.titleMedium!
                            .copyWith(
                              color: TColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // أزرار الحذف والتعديل في الزاوية
            Positioned(
              top: 0,
              left: 0, // للغة العربية
              child: Row(
                children: [
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(
                      Iconsax.edit,
                      size: 18,
                      color: TColors.primary,
                    ),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Iconsax.trash,
                      size: 18,
                      color: Colors.red,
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
}
