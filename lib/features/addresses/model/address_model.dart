import 'package:cloud_firestore/cloud_firestore.dart';

class AddressModel {
  String id;
  String name; // اسم المنطقة أو العنوان (مثل: غزة - الرمال)
  String phoneNumber;
  String landmark; // المعالم (الحقل الجديد)
  double shippingCost; // سعر التوصيل لهذه المنطقة
  DateTime? dateTime;
  bool selectedAddress;

  AddressModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.landmark,
    this.shippingCost = 0.0,
    this.selectedAddress = false,
    this.dateTime,
  });

  // تحويل البيانات من Map (قاعدة البيانات) إلى Object
  static AddressModel empty() =>
      AddressModel(id: '', name: '', phoneNumber: '', landmark: '');

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'Name': name,
      'PhoneNumber': phoneNumber,
      'Landmark': landmark,
      'ShippingCost': shippingCost,
      'DateTime': DateTime.now(),
      'SelectedAddress': selectedAddress,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> data) {
    return AddressModel(
      id: data['id'] ?? '',
      name: data['Name'] ?? '',
      phoneNumber: data['PhoneNumber'] ?? '',
      landmark: data['Landmark'] ?? '',
      shippingCost: double.parse((data['ShippingCost'] ?? 0.0).toString()),
      selectedAddress: data['SelectedAddress'] ?? false,
      dateTime: data['DateTime']?.toDate(),
    );
  }

  factory AddressModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return AddressModel(
      id: snapshot.id,
      name: data['Name'] ?? '',
      phoneNumber: data['PhoneNumber'] ?? '',
      landmark: data['Landmark'] ?? '',
      shippingCost: double.parse((data['ShippingCost'] ?? 0.0).toString()),
      selectedAddress: data['SelectedAddress'] ?? false,
      dateTime: (data['DateTime'] as Timestamp?)?.toDate(),
    );
  }
}
