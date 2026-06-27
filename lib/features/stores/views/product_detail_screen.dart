import 'package:admin_store_app/core/common/widgets/images/t_rounded_image.dart';
import 'package:admin_store_app/features/stores/models/product_model.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar متحرك مع صور المنتج
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: PageView.builder(
                itemCount: product.images?.length ?? 1,
                itemBuilder: (context, index) => TRoundedImage(
                  imageType: ImageType.network,
                  image: product.images != null && product.images!.isNotEmpty
                      ? product.images![index]
                      : product.thumbnail,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "${product.price} \$",
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Divider(height: 30),

                  // الماركة
                  if (product.brande != null) ...[
                    Text(
                      "الماركة: ${product.brande!.name}",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 15),
                  ],

                  // الوصف
                  Text(
                    "الوصف",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    product.description ?? "لا يوجد وصف لهذا المنتج",
                    style: TextStyle(color: Colors.grey[700], height: 1.5),
                  ),

                  SizedBox(height: 20),

                  // الخصائص (Attributes)
                  if (product.productAttribute != null)
                    ...product.productAttribute!
                        .map(
                          (attr) => Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  attr.name ?? "",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Wrap(
                                  spacing: 8,
                                  children: attr.values!
                                      .map((v) => Chip(label: Text(v)))
                                      .toList(),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
