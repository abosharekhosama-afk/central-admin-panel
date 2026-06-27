import 'package:admin_store_app/features/BankNotification/controller/notification_bank_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserTransactionModel {
  final String id;
  final double amount;
  final String type;
  final String status; // pending_payment أو completed
  final DateTime? date; // تاريخ الإنشاء البدئي
  final String description;
  final String orderId;
  final String senderName;
  // حقول اختيارية تظهر بعد التفعيل المكتمل الناجح
  final DateTime? completedAt;
  final TransactionTypeInfo transactionType;
  final String? note;

  UserTransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.status,
    this.date,
    required this.description,
    required this.orderId,
    required this.senderName,
    this.completedAt,
    required this.transactionType,
    this.note,
  });

  factory UserTransactionModel.fromFirestore(
    Map<String, dynamic> json,
    String docId,
  ) {
    return UserTransactionModel(
      id: docId,
      amount: json[TransactionFields.amount] != null
          ? double.tryParse(json[TransactionFields.amount].toString()) ?? 0.0
          : 0.0,
      type: json[TransactionFields.type] ?? 'purchase',
      status: json[TransactionFields.status] ?? 'pending_payment',
      date: (json[TransactionFields.date] as Timestamp?)?.toDate(),
      description: json[TransactionFields.description] ?? '',
      orderId: json[TransactionFields.orderId] ?? '',
      senderName: json[TransactionFields.senderName] ?? '',
      // إسناد حقول الاستكمال (إن وجدت)
      completedAt: (json[TransactionFields.completedAt] as Timestamp?)
          ?.toDate(),

      transactionType: parseType(
        json[TransactionFields.transactionType]?.toString(),
      ),
      note: json[TransactionFields.note],
    );
  }

  Map<String, dynamic> toFirestoremm() {
    return {
      TransactionFields.id: id,
      TransactionFields.amount: amount,
      TransactionFields.type: type,
      TransactionFields.status: status,
      TransactionFields.date: date != null ? Timestamp.fromDate(date!) : null,
      TransactionFields.description: description,
      TransactionFields.orderId: orderId,
      TransactionFields.senderName: senderName,
      // لا ترفع الحقول الإضافية إلا لو كانت ممتلئة فعلياً
      if (completedAt != null)
        TransactionFields.completedAt: Timestamp.fromDate(completedAt!),
      TransactionFields.transactionType: transactionType,
      if (note != null) TransactionFields.note: note,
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

// أسماء الحقول لكولكشن Transactions الفرعي
class TransactionFields {
  static const String collectionName = "Transactions";
  static const String id = "id";
  static const String amount = "amount";
  static const String type = "type";
  static const String status = "status";
  static const String date = "date";
  static const String description = "description";
  static const String orderId = "orderId";
  static const String senderName = "senderName";
  // حقول التحديث المكتمل
  static const String completedAt = "completedAt";
  static const String transactionType = "transactionType";
  static const String note = "note";
}
