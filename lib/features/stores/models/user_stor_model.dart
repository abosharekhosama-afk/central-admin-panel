import 'dart:core';

import 'package:admin_store_app/features/stores/models/address_model.dart';
import 'package:admin_store_app/features/stores/models/wallet_model.dart';
import 'package:admin_store_app/utils/constants/enums.dart';
import 'package:admin_store_app/utils/formatters/formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StoreModel {
  final String storeId;
  String firstName;
  String lastName;
  final String storName;
  final String email;
  String phoneNumber;
  String banckAcountNumber;
  String profilePicture;
  String storeLogo;
  String storeBanner;
  String storeDescription;
  AddressModel addressModel;
  bool isOpen;
  Map<String, Map<String, dynamic>>? workingHours;
  StoreStatus storeStatus;
  bool isVerified;
  double commissionRate;
  double totalSales;
  double rating;
  DateTime? createdAt;
  DateTime? updatedAt;
  String fcmToken; // الحقل الجديد للإشعارات
  WalletModel wallet;
  StoreModel({
    required this.storeId,
    this.fcmToken = "", // قيمة افتراضية فارغة
    required this.firstName,
    required this.lastName,
    required this.storName,
    required this.banckAcountNumber,
    required this.storeLogo,
    required this.storeBanner,
    required this.storeDescription,
    required this.email,
    required this.phoneNumber,
    required this.profilePicture,
    required this.addressModel,
    required this.isOpen,
    required this.isVerified,
    required this.rating,
    required this.storeStatus,
    required this.workingHours,
    required this.commissionRate,
    required this.totalSales,
    required this.createdAt,
    required this.updatedAt,
    required this.wallet,
  });

  static String get getStoreCollectionName => "Stores";
  static String get getStoreId => "storeId";
  static String get getFcmToken => "fcmToken";
  static String get getUpdatedAt => "updatedAt";
  static String get getCreatedAt => "createdAt";
  static String get getTotalSales => "totalSales";
  static String get getCommissionRate => "commissionRate";
  static String get getStoreStatus => "storeStatus";
  static String get getRating => "rating";
  static String get getIsVerified => "isVerified";
  static String get getIsOpen => "isOpen";
  static String get getBanckAcountNumber => "banckAcountNumber";
  static String get getAddressModel => "addressModel";
  static String get getProfilePicture => "profilePicture";
  static String get getPhoneNumber => "phoneNumber";
  static String get getStoreDescription => "storeDescription";
  static String get getStoreBanner => "storeBanner";
  static String get getStoreLogo => "storeLogo";
  static String get getStorName => "storName";
  static String get getEmail => "email";
  static String get getLastName => "lastName";
  static String get getFirstName => "firstName";
  static String get getWorkingHours => "workingHours";
  static String get getWallet => "wallet";

  String get fullName => "$firstName $lastName";

  String get formattedPhoneNo => TFormatter.formatPhoneNumber(phoneNumber);

  String get fullAddress => addressModel.fullAddress;

  static List<String> nameParts(fullName) => fullName.split(" ");

  static String generateUsername(fullName) {
    List<String> nameParts = fullName.split(" ");
    String firstName = nameParts[0].toLowerCase();
    String lastName = nameParts.length > 1 ? nameParts[1].toLowerCase() : "";

    String cameCaseUserName = "$firstName$lastName";
    String userNameWithPrefix = "unt_$cameCaseUserName";
    return userNameWithPrefix;
  }

  static StoreModel empty() => StoreModel(
    storeId: "",
    firstName: "",
    lastName: "",
    storName: "",
    storeLogo: "",
    storeBanner: "",
    storeDescription: "",
    email: "",
    phoneNumber: "",
    banckAcountNumber: "",
    profilePicture: "",
    addressModel: AddressModel.empty(),
    isOpen: false,
    isVerified: false,
    rating: 0.0,
    storeStatus: StoreStatus.suspended,
    workingHours: null,
    commissionRate: 0.0,
    totalSales: 0.0,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    wallet: WalletModel.empty(),
  );

  Map<String, dynamic> toJson() {
    return {
      getStoreId: storeId,
      getFcmToken: fcmToken, // إضافة التوكن هنا
      getFirstName: firstName,
      getLastName: lastName,
      getStorName: storName,
      getEmail: email,
      getPhoneNumber: phoneNumber,
      getProfilePicture: profilePicture,
      getStoreLogo: storeLogo,
      getStoreBanner: storeBanner,
      getStoreDescription: storeDescription,
      getBanckAcountNumber: banckAcountNumber,
      getAddressModel: addressModel.toJson(),
      getIsOpen: isOpen,
      getWorkingHours: workingHours,
      getStoreStatus: storeStatus.name,
      getIsVerified: isVerified,
      getCommissionRate: commissionRate,
      getTotalSales: totalSales,
      getRating: rating,
      getCreatedAt: createdAt,
      getUpdatedAt: updatedAt,
      getWallet: wallet,
    };
  }

  StoreModel copyWith({
    String? storeId,
    String? firstName,
    String? lastName,
    String? storName,
    String? email,
    String? phoneNumber,
    String? profilePicture,
    String? storeLogo,
    String? storeBanner,
    String? storeDescription,
    String? banckAcountNumber,
    AddressModel? addressModel,
    bool? isOpen,
    Map<String, Map<String, dynamic>>? workingHours,
    StoreStatus? storeStatus,
    bool? isVerified,
    double? commissionRate,
    double? totalSales,
    double? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StoreModel(
      storeId: storeId ?? this.storeId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      storName: storName ?? this.storName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePicture: profilePicture ?? this.profilePicture,
      storeLogo: storeLogo ?? this.storeLogo,
      storeBanner: storeBanner ?? this.storeBanner,
      storeDescription: storeDescription ?? this.storeDescription,
      banckAcountNumber: banckAcountNumber ?? this.banckAcountNumber,
      addressModel: addressModel ?? this.addressModel,
      isOpen: isOpen ?? this.isOpen,
      workingHours: workingHours ?? this.workingHours,
      storeStatus: storeStatus ?? this.storeStatus,
      isVerified: isVerified ?? this.isVerified,
      commissionRate: commissionRate ?? this.commissionRate,
      totalSales: totalSales ?? this.totalSales,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      wallet: wallet ?? this.wallet,
    );
  }

  factory StoreModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    if (document.data() != null) {
      final data = document.data()!;
      return StoreModel(
        storeId: document.id,
        fcmToken: data[getFcmToken] ?? "", // قراءة التوكن هنا
        firstName: data[getFirstName] ?? "",
        lastName: data[getLastName] ?? "",
        storName: data[getStorName] ?? "",
        email: data[getEmail] ?? "",
        phoneNumber: data[getPhoneNumber] ?? "",
        profilePicture: data[getProfilePicture] ?? "",
        storeLogo: data[getStoreLogo] ?? "",
        storeBanner: data[getStoreBanner] ?? "",
        storeDescription: data[getStoreDescription] ?? "",
        banckAcountNumber: data[getBanckAcountNumber] ?? "",
        addressModel: AddressModel.fromMap(data[getAddressModel] ?? {}),
        isOpen: data[getIsOpen] ?? false,
        workingHours: data[getWorkingHours],
        storeStatus: StoreStatus.values.firstWhere(
          (e) => e.name == data[getStoreStatus],
          orElse: () => StoreStatus.suspended,
        ),
        isVerified: data[getIsVerified] ?? false,
        commissionRate: (data[getCommissionRate] ?? 0.0).toDouble(),
        totalSales: (data[getTotalSales] ?? 0.0).toDouble(),
        rating: (data[getRating] ?? 0.0).toDouble(),
        createdAt: data[getCreatedAt] != null
            ? (data[getCreatedAt] as Timestamp).toDate()
            : null,
        updatedAt: data[getUpdatedAt] != null
            ? (data[getUpdatedAt] as Timestamp).toDate()
            : null,
        wallet: WalletModel.fromMap(data[getWallet]),
      );
    } else {
      return StoreModel.empty();
    }
  }
}
