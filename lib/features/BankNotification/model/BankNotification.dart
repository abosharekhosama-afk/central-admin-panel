// Enum لتعريف حالات الفلترة (Transaction Types)
import 'package:cloud_firestore/cloud_firestore.dart';
/*
enum NotificationType {
  autoConfirmedUnique,
  autoConfirmedFuzzy,
  unmatchedAmount,
  ambiguousMultipleAmounts,
  missingAmount, // من كولكشن FailedNotifications
  systemError,
}

class BankNotification {
  final String id;
  final String rawText;
  final double? amount;
  final String senderName;
  final NotificationType type;
  final DateTime createdAt;

  BankNotification({
    required this.id,
    required this.rawText,
    this.amount,
    required this.senderName,
    required this.type,
    required this.createdAt,
  });

  // Factory لتحويل بيانات Firestore إلى Object
  factory BankNotification.fromFirestore(Map<String, dynamic> data, String id) {
    return BankNotification(
      id: id,
      rawText: data['rawText'] ?? '',
      amount: data['amount']?.toDouble(),
      senderName: data['senderFromBank'] ?? 'غير معروف',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      type: _parseType(data['transactionType'] ?? data['errorType']),
    );
  }

  static NotificationType _parseType(String? type) {
    switch (type) {
      case 'auto_confirmed_unique':
        return NotificationType.autoConfirmedUnique;
      case 'auto_confirmed_fuzzy':
        return NotificationType.autoConfirmedFuzzy;
      case 'unmatched_amount':
        return NotificationType.unmatchedAmount;
      case 'ambiguous_multiple_amounts':
        return NotificationType.ambiguousMultipleAmounts;
      case 'MISSING_AMOUNT':
        return NotificationType.missingAmount;
      default:
        return NotificationType.systemError;
    }
  }
}
*/