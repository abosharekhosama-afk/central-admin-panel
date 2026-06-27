import 'package:cloud_firestore/cloud_firestore.dart';

class ShippingRateModel {
  final String id; // المعرف: غزة_الشيخ رضوان_الشارع الاول
  final String governorate;
  final String city;
  final String street;
  final double deliveryFee;
  final List<String> landmarks;
  final Timestamp? updatedAt;

  ShippingRateModel({
    required this.id,
    required this.governorate,
    required this.city,
    required this.street,
    required this.deliveryFee,
    required this.landmarks,
    this.updatedAt,
  });

  // توليد المعرف الموحد تلقائياً بناءً على الحقول الجغرافية
  static String generateId(String gov, String city, String street) {
    return "${gov.trim()}_${city.trim()}_${street.trim()}";
  }

  // تحويل البيانات القادمة من Firebase (Map) إلى Model
  factory ShippingRateModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) return ShippingRateModel.empty();

    // هنا نقوم بالتحقق لضمان قراءة السعر سواء كان مخزناً باسم deliveryFee أو fee
    final feeValue = data['deliveryFee'] ?? data['fee'] ?? 0.0;

    return ShippingRateModel(
      id: snapshot.id,
      governorate: data['governorate'] ?? data['gov'] ?? '',
      city: data['city'] ?? '',
      street: data['street'] ?? '',
      deliveryFee: feeValue is int ? feeValue.toDouble() : (feeValue as double),
      landmarks: List<String>.from(data['landmarks'] ?? []),
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  // تحويل البيانات من الـ Model إلى Map لإرسالها أو تحديثها في Firebase
  Map<String, dynamic> toJson() {
    return {
      'governorate': governorate,
      'gov':
          governorate, // نرسل الاثنين مؤقتاً لضمان عدم كسر أي أجزاء أخرى بالتطبيق
      'city': city,
      'street': street,
      'deliveryFee': deliveryFee,
      'fee': deliveryFee, // نرسل الاثنين مؤقتاً لتوحيد المستندات
      'landmarks': landmarks,
      'updatedAt': updatedAt ?? FieldValue.serverTimestamp(),
    };
  }

  // نموذج فارغ للحالات الاحتياطية
  factory ShippingRateModel.empty() => ShippingRateModel(
    id: '',
    governorate: '',
    city: '',
    street: '',
    deliveryFee: 0.0,
    landmarks: [],
  );
}
