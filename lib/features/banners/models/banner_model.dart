import 'package:cloud_firestore/cloud_firestore.dart';

class BannerModel {
  String id;
  String imageUrl;
  String targetScreen;
  bool acttive;

  BannerModel({
    required this.id,
    required this.imageUrl,
    required this.targetScreen,
    required this.acttive,
  });

  Map<String, dynamic> toJson() {
    return {
      "BannerId": id,
      "ImageUrl": imageUrl,
      "TargetScreen": targetScreen,
      "Acttive": acttive,
    };
  }

  factory BannerModel.fromsnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return BannerModel(
      id: snapshot.id,
      imageUrl: data["ImageUrl"] ?? "",
      targetScreen: data["TargetScreen"] ?? "",
      acttive: data["Acttive"] ?? false,
    );
  }
}
