class AddressLocationModel {
  final String governorate; // المحافظة
  final String city; // الحي / المدينة
  final String street; // الشارع
  final List<String> landmarks; // المعالم
  final double deliveryFee; // نظام التسعير

  AddressLocationModel({
    required this.governorate,
    required this.city,
    required this.street,
    required this.landmarks,
    required this.deliveryFee,
  });

  // تحويل البيانات من Firebase
  factory AddressLocationModel.fromSnapshot(Map<String, dynamic> data) {
    return AddressLocationModel(
      governorate: data['governorate'] ?? '',
      city: data['city'] ?? '',
      street: data['street'] ?? '',
      landmarks: List<String>.from(data['landmarks'] ?? []),
      deliveryFee: double.parse((data['deliveryFee'] ?? 0).toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'governorate': governorate,
      'city': city,
      'street': street,
      'landmarks': landmarks,
      'deliveryFee': deliveryFee,
    };
  }
}
