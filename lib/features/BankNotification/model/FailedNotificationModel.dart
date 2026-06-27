import 'package:admin_store_app/features/BankNotification/controller/notification_bank_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FailedNotificationModel {
  final String id;
  final String rawText;
  final TransactionTypeInfo errorType;
  final String errorMessage;
  final String extractedName;
  final DateTime? receivedAt;
  final String status;

  FailedNotificationModel({
    required this.id,
    required this.rawText,
    required this.errorType,
    required this.errorMessage,
    required this.extractedName,
    this.receivedAt,
    required this.status,
  });

  // التحويل من Firebase Dictionary إلى Dart Object
  factory FailedNotificationModel.fromFirestore(
    Map<String, dynamic> json,
    String docId,
  ) {
    return FailedNotificationModel(
      id: docId,
      rawText: json[FailedFields.rawText] ?? '',
      errorType: parseType(json[FailedFields.errorType]?.toString()),
      errorMessage: json[FailedFields.errorMessage] ?? '',
      extractedName: json[FailedFields.extractedName] ?? 'Unknown',
      receivedAt: (json[FailedFields.receivedAt] as Timestamp?)?.toDate(),
      status: json[FailedFields.status] ?? 'unresolved',
    );
  }

  // في حال احتجت لتحويل الكائن إلى Map مجدداً
  Map<String, dynamic> toFirestore() {
    return {
      FailedFields.rawText: rawText,
      FailedFields.errorType: errorType,
      FailedFields.errorMessage: errorMessage,
      FailedFields.extractedName: extractedName,
      FailedFields.receivedAt: receivedAt != null
          ? Timestamp.fromDate(receivedAt!)
          : null,
      FailedFields.status: status,
    };
  }

  static TransactionTypeInfo parseType(String? type) {
    switch (type) {
      case 'auto_confirmed_unique_with_name':
        return TransactionTypeInfo.autoConfirmedUniqueWithName;
      case 'auto_confirmed_fuzzy':
        return TransactionTypeInfo.autoConfirmedFuzzy;
      case 'manual_confirmed':
        return TransactionTypeInfo.manualConfirmed;
      case 'unmatched_amount':
        return TransactionTypeInfo.unmatchedAmount;
      case 'unmatched_sender_name':
        return TransactionTypeInfo.unmatchedSenderName;
      case 'manual_review':
        return TransactionTypeInfo.manualReview;
      case 'MISSING_AMOUNT':
        return TransactionTypeInfo.missingAmount;
      case 'SYSTEM_ERROR':
        return TransactionTypeInfo.systemError;
      default:
        return TransactionTypeInfo.systemError;
    }
  }
}

// أسماء الحقول لكولكشن FailedNotifications
class FailedFields {
  static const String collectionName = "FailedNotifications";
  static const String rawText = "rawText";
  static const String errorType = "errorType";
  static const String errorMessage = "errorMessage";
  static const String extractedName = "extractedName";
  static const String receivedAt = "receivedAt";
  static const String status = "status";
}
