import 'package:cloud_firestore/cloud_firestore.dart';

class DailyItemTotal {
  const DailyItemTotal({
    required this.id,
    required this.dateKey,
    required this.monthKey,
    required this.yearKey,
    required this.itemId,
    required this.itemNameSnapshot,
    required this.unitSnapshot,
    required this.quantity,
    this.updatedAt,
  });

  final String id;
  final int dateKey;
  final int monthKey;
  final int yearKey;
  final String itemId;
  final String itemNameSnapshot;
  final String unitSnapshot;
  final int quantity;
  final DateTime? updatedAt;

  factory DailyItemTotal.fromMap(String id, Map<String, dynamic> map) {
    return DailyItemTotal(
      id: id,
      dateKey: (map['dateKey'] as num?)?.toInt() ?? 0,
      monthKey: (map['monthKey'] as num?)?.toInt() ?? 0,
      yearKey: (map['yearKey'] as num?)?.toInt() ?? 0,
      itemId: (map['itemId'] as String?) ?? '',
      itemNameSnapshot: (map['itemNameSnapshot'] as String?) ?? '',
      unitSnapshot: '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      updatedAt: _readDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dateKey': dateKey,
      'monthKey': monthKey,
      'yearKey': yearKey,
      'itemId': itemId,
      'itemNameSnapshot': itemNameSnapshot,
      'unitSnapshot': unitSnapshot,
      'quantity': quantity,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _readDate(dynamic raw) {
    if (raw is Timestamp) {
      return raw.toDate();
    }
    if (raw is DateTime) {
      return raw;
    }
    return null;
  }
}
