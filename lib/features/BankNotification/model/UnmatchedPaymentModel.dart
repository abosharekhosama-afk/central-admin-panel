import 'package:admin_store_app/features/BankNotification/controller/notification_bank_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UnmatchedPaymentModel {
  final String id;
  final String rawText;
  final double amount;
  final String senderFromBank;
  final TransactionTypeInfo transactionType;
  final DateTime? createdAt;

  UnmatchedPaymentModel({
    required this.id,
    required this.rawText,
    required this.amount,
    required this.senderFromBank,
    required this.transactionType,
    this.createdAt,
  });

  factory UnmatchedPaymentModel.fromFirestore(
    Map<String, dynamic> json,
    String docId,
  ) {
    return UnmatchedPaymentModel(
      id: docId,
      rawText: json[UnmatchedFields.rawText] ?? '',
      amount: json[UnmatchedFields.amount] != null
          ? double.tryParse(json[UnmatchedFields.amount].toString()) ?? 0.0
          : 0.0,
      senderFromBank: json[UnmatchedFields.senderFromBank] ?? '',
      transactionType: parseType(
        json[UnmatchedFields.transactionType]?.toString(),
      ),
      createdAt: (json[UnmatchedFields.createdAt] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      UnmatchedFields.rawText: rawText,
      UnmatchedFields.amount: amount,
      UnmatchedFields.senderFromBank: senderFromBank,
      UnmatchedFields.transactionType: transactionType,
      UnmatchedFields.createdAt: createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : null,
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

// أسماء الحقول لكولكشن UnmatchedPayments
class UnmatchedFields {
  static const String collectionName = "UnmatchedPayments";
  static const String rawText = "rawText";
  static const String amount = "amount";
  static const String senderFromBank = "senderFromBank";
  static const String transactionType = "transactionType";
  static const String createdAt = "createdAt";
}
