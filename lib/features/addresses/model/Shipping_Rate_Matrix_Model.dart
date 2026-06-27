import 'package:cloud_firestore/cloud_firestore.dart';

class ShippingRateMatrixModel {
  final String id; // المعرف المدمج: fromGov_fromCity__toGov_toCity
  final String fromGovernorate;
  final String fromCity;
  final String fromStreet; // يمكن إضافة حقل الشارع إذا لزم الأمر
  final String toGovernorate;
  final String toCity;
  final String toStreet; // يمكن إضافة حقل الشارع إذا لزم الأمر
  final double deliveryFee;
  final Timestamp? updatedAt;

  ShippingRateMatrixModel({
    required this.id,
    required this.fromGovernorate,
    required this.fromCity,
    required this.fromStreet,
    required this.toGovernorate,
    required this.toCity,
    required this.toStreet,
    required this.deliveryFee,
    this.updatedAt,
  });

  // توليد المعرف الفريد للمستند لضمان O(1) Fetch
  static String generateMatrixId({
    required String fromID,
    required String toID,
    /*required String fromGov,
    required String fromCity,
    required String toGov,
    required String toCity,*/
  }) {
    return "${fromID.trim()}__${toID.trim()}";
    //return "${fromGov.trim()}_${fromCity.trim()}__${toGov.trim()}_${toCity.trim()}";
  }

  // تحويل البيانات القادمة من الفايرستور
  factory ShippingRateMatrixModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) return ShippingRateMatrixModel.empty();

    return ShippingRateMatrixModel(
      id: snapshot.id,
      fromGovernorate: data['fromGovernorate'] ?? '',
      fromCity: data['fromCity'] ?? '',
      fromStreet: data['fromStreet'] ?? '',
      toGovernorate: data['toGovernorate'] ?? '',
      toCity: data['toCity'] ?? '',
      toStreet: data['toStreet'] ?? '',
      deliveryFee: double.parse((data['deliveryFee'] ?? 0).toString()),
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  // تحويل البيانات إلى خريطة لإرسالها للفايرستور (تم إلغاء حقل fee بنجاح)
  Map<String, dynamic> toJson() {
    return {
      'fromGovernorate': fromGovernorate,
      'fromCity': fromCity,
      'fromStreet': fromStreet,
      'toGovernorate': toGovernorate,
      'toCity': toCity,
      'toStreet': toStreet,
      'deliveryFee': deliveryFee,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static ShippingRateMatrixModel empty() => ShippingRateMatrixModel(
    id: '',
    fromGovernorate: '',
    fromCity: '',
    fromStreet: '',
    toGovernorate: '',
    toCity: '',
    toStreet: '',
    deliveryFee: 0.0,
  );
}
