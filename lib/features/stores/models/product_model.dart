import 'package:admin_store_app/features/stores/models/brand_model.dart';
import 'package:admin_store_app/features/stores/models/product_attribute_model.dart';
import 'package:admin_store_app/features/stores/models/product_variation_model.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  String id;
  String storId;
  int stock;
  String? sku;
  double price;
  String title;
  DateTime? date;
  double salePrice;
  String thumbnail;
  bool? isFeatured;
  BrandModel? brande;
  String? description;
  String? categoryId;
  List<String>? images;
  String productType;
  ProductVisibility productVisibility;
  List<ProductAttributeModel>? productAttribute;
  List<ProductVariationModel>? productVariation;

  ProductModel({
    required this.id,
    required this.storId,
    required this.title,
    required this.stock,
    required this.price,
    required this.thumbnail,
    required this.productType,
    this.sku,
    this.brande,
    this.date,
    this.images,
    this.salePrice = 0.0,
    this.isFeatured,
    this.categoryId,
    this.description,
    this.productAttribute,
    this.productVariation,
    this.productVisibility = ProductVisibility.published,
  });

  bool get isSingleProduct =>
      productType == ProductType.single.name ||
      productType == ProductType.single.toString();

  bool get isVariableProduct =>
      productType == ProductType.variable.name ||
      productType == ProductType.variable.toString();

  static ProductModel empty() => ProductModel(
    id: "",
    storId: "",
    title: "",
    stock: 0,
    price: 0,
    thumbnail: "",
    productType: "",
  );

  Map<String, dynamic> toJson() {
    return {
      "StorId": storId,
      "SKU": sku,
      "Title": title,
      "Stock": stock,
      "Price": price,
      "Images": images ?? [],
      "Thumbnail": thumbnail,
      "SalePrice": salePrice,
      "IsFeatured": isFeatured,
      "CategoryId": categoryId,
      "Brande": brande?.toJson(),
      "Description": description,
      "ProductType": productType,
      "ProductVisibility": productVisibility.name,
      "ProductAttribute": productAttribute != null
          ? productAttribute!.map((e) => e.toJson()).toList()
          : [],
      "ProductVariation": productVariation != null
          ? productVariation!.map((e) => e.toJson()).toList()
          : [],
    };
  }

  factory ProductModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    return ProductModel(
      id: document.id,
      storId: data["StorId"] ?? "",
      title: data["Title"],
      stock: data["Stock"] ?? 0,
      price: double.parse((data["Price"] ?? 0.0).toString()),
      thumbnail: data["Thumbnail"] ?? "",
      brande: data["Brande"] != null
          ? BrandModel.fromJson(Map<String, dynamic>.from(data["Brande"]))
          : BrandModel.empty(),
      categoryId: data["CategoryId"] ?? "",
      productType: data["ProductType"] ?? "",
      productVisibility: ProductVisibility.values.firstWhere(
        (visibility) => visibility.name == data["ProductVisibility"],
        orElse: () => ProductVisibility.published,
      ),
      description: data["Description"] ?? "",
      images: data["Images"] != null ? List<String>.from(data["Images"]) : [],
      isFeatured: data["IsFeatured"] ?? false,
      productAttribute: (data["ProductAttribute"] as List<dynamic>)
          .map((e) => ProductAttributeModel.fromJson(e))
          .toList(),
      productVariation: (data["ProductVariation"] as List<dynamic>)
          .map((e) => ProductVariationModel.fromJson(e))
          .toList(),
      salePrice: double.parse((data["SalePrice"] ?? 0.0).toString()),
      sku: data["SKU"],
    );
  }

  factory ProductModel.fromQuerySnapshot(
    QueryDocumentSnapshot<Object?> document,
  ) {
    final data = document.data() as Map<String, dynamic>;
    return ProductModel(
      id: document.id,
      storId: data["StorId"] ?? "",
      title: data["Title"] ?? "",
      stock: data["Stock"] ?? 0,
      price: double.parse((data["Price"] ?? 0.0).toString()),
      thumbnail: data["Thumbnail"] ?? "",
      brande: data["Brande"] != null
          ? BrandModel.fromJson(Map<String, dynamic>.from(data["Brande"]))
          : BrandModel.empty(),
      categoryId: data["CategoryId"] ?? "",
      productType: data["ProductType"] ?? "",
      productVisibility: ProductVisibility.values.firstWhere(
        (visibility) => visibility.name == data["ProductVisibility"],
        orElse: () => ProductVisibility.published,
      ),
      description: data["Description"] ?? "",
      images: data["Images"] != null ? List<String>.from(data["Images"]) : [],
      isFeatured: data["IsFeatured"] ?? false,
      productAttribute: (data["ProductAttribute"] as List<dynamic>)
          .map((e) => ProductAttributeModel.fromJson(e))
          .toList(),
      productVariation: (data["ProductVariation"] as List<dynamic>)
          .map((e) => ProductVariationModel.fromJson(e))
          .toList(),
      salePrice: double.parse((data["SalePrice"] ?? 0.0).toString()),
      sku: data["SKU"],
    );
  }
}
