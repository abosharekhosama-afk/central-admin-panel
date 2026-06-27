class ProductVariationModel {
  final String id;
  String sku;
  String image;
  String? description;
  double price;
  double salePrice;
  int stock;
  Map<String, String> attributeValues;

  ProductVariationModel({
    required this.id,
    required this.attributeValues,
    this.sku = "",
    this.image = "",
    this.description = "",
    this.price = 0.0,
    this.salePrice = 0.0,
    this.stock = 0,
  });

  static ProductVariationModel empty() =>
      ProductVariationModel(id: "", attributeValues: {});

  Map<String, Object?> toJson() {
    return {
      "Id": id,
      "Image": image,
      "Sku": sku,
      "Description": description,
      "Price": price,
      "SalePrice": salePrice,
      "Stock": stock,
      "AttributeValues": attributeValues,
    };
  }

  factory ProductVariationModel.fromJson(Map<String, dynamic> document) {
    final data = document;
    if (data.isEmpty) return ProductVariationModel.empty();
    return ProductVariationModel(
      id: data["Id"] ?? "",
      attributeValues: Map<String, String>.from(data["AttributeValues"]),
      description: data["Description"] ?? "",
      image: data["Image"] ?? "",
      price: double.parse((data["Price"] ?? 0.0).toString()),
      salePrice: double.parse((data["SalePrice"] ?? 0.0).toString()),
      sku: data["Sku"] ?? "",
      stock: data["Stock"] ?? 0,
    );
  }
}
