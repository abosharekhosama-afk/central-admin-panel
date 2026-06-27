import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';

class TImageService {
  static final _storage = FirebaseStorage.instance;
  static final _picker = ImagePicker();

  /// اختيار صورة من المعرض
  static Future<XFile?> pickImage() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
    } catch (e) {
      throw 'حدث خطأ أثناء اختيار الصورة: $e';
    }
  }

  /// رفع الصورة إلى Firebase Storage
  static Future<String> uploadImage(String path, XFile image) async {
    try {
      final ref = _storage
          .ref(path)
          .child(DateTime.now().millisecondsSinceEpoch.toString());
      await ref.putFile(File(image.path));
      final url = await ref.getDownloadURL();
      return url;
    } on FirebaseException catch (e) {
      throw 'خطأ في Firebase Storage: ${e.message}';
    } on PlatformException catch (e) {
      throw 'خطأ في النظام: ${e.message}';
    } catch (e) {
      throw 'حدث خطأ غير متوقع أثناء الرفع.';
    }
  }
}
