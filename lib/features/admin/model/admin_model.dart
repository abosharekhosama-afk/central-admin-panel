import 'package:cloud_firestore/cloud_firestore.dart';

class AdminModel {
  final String id;
  String firstName;
  String lastName;
  final String email;
  String phoneNumber;
  String profilePicture;
  String role;

  AdminModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.profilePicture = '',
    this.role = 'admin',
  });

  // الاسم الكامل كدالة مساعدة
  String get fullName => '$firstName $lastName';

  // تحويل البيانات إلى JSON لإرسالها لـ Firestore
  Map<String, dynamic> toJson() {
    return {
      TAdminFields.firstName: firstName,
      TAdminFields.lastName: lastName,
      TAdminFields.email: email,
      TAdminFields.phoneNumber: phoneNumber,
      TAdminFields.profilePicture: profilePicture,
      TAdminFields.role: role,
      TAdminFields.createdAt: FieldValue.serverTimestamp(),
    };
  }

  // إنشاء كائن من DocumentSnapshot (جلب البيانات من Firestore)
  factory AdminModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    if (document.data() != null) {
      final data = document.data()!;
      return AdminModel(
        id: document.id,
        firstName: data[TAdminFields.firstName] ?? '',
        lastName: data[TAdminFields.lastName] ?? '',
        email: data[TAdminFields.email] ?? '',
        phoneNumber: data[TAdminFields.phoneNumber] ?? '',
        profilePicture: data[TAdminFields.profilePicture] ?? '',
        role: data[TAdminFields.role] ?? 'admin',
      );
    } else {
      throw Exception("Document is empty");
    }
  }
}

class TAdminFields {
  static const String id = 'id';
  static const String firstName = 'firstName';
  static const String lastName = 'lastName';
  static const String email = 'email';
  static const String phoneNumber = 'phoneNumber';
  static const String profilePicture = 'profilePicture';
  static const String role = 'role'; // قيمة ثابتة 'admin'
  static const String createdAt = 'createdAt';
}
