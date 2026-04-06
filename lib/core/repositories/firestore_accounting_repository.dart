import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/daily_item_total.dart';
import '../models/menu_item_model.dart';
import '../utils/business_date.dart';
import 'accounting_repository.dart';

class FirestoreAccountingRepository implements AccountingRepository {
  FirestoreAccountingRepository({required this.firestore, required this.auth});

  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  String get _uid {
    final user = auth.currentUser;
    if (user == null) {
      throw StateError('Owner must be signed in before accessing data.');
    }
    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> get _ownerDoc =>
      firestore.collection('users').doc(_uid);

  CollectionReference<Map<String, dynamic>> get _menuCollection =>
      _ownerDoc.collection('menu_items');

  CollectionReference<Map<String, dynamic>> get _totalCollection =>
      _ownerDoc.collection('daily_item_totals');

  @override
  Future<void> ensureOwnerProfile({required String email}) async {
    await _ownerDoc.set({
      'email': email,
      'displayName': 'Chủ quán',
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<List<MenuItemModel>> fetchMenuItems({
    bool includeArchived = false,
  }) async {
    final snapshot = await _menuCollection.orderBy('sortOrder').get();

    final items = snapshot.docs
        .map((doc) => MenuItemModel.fromMap(doc.id, doc.data()))
        .toList();
    if (includeArchived) {
      return items;
    }
    return items.where((item) => item.isActive).toList();
  }

  @override
  Stream<List<MenuItemModel>> menuItemsStream() {
    return _menuCollection.orderBy('sortOrder').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }
 
  @override
  Future<void> saveMenuItem(MenuItemModel item) async {
    final reference = item.id.isEmpty
        ? _menuCollection.doc()
        : _menuCollection.doc(item.id);
    final model = item.id.isEmpty ? item.copyWith(id: reference.id) : item;
    await reference.set(model.toMap(), SetOptions(merge: true));
    await _syncDailyTotalSnapshots(model);
  }

  Future<void> _syncDailyTotalSnapshots(MenuItemModel item) async {
    final totalsSnapshot = await _totalCollection
        .where('itemId', isEqualTo: item.id)
        .get();
    if (totalsSnapshot.docs.isEmpty) {
      return;
    }

    WriteBatch batch = firestore.batch();
    var operationCount = 0;

    for (final doc in totalsSnapshot.docs) {
      batch.set(doc.reference, {
        'itemNameSnapshot': item.name,
        'unitSnapshot': item.unit,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      operationCount++;

      if (operationCount == 400) {
        await batch.commit();
        batch = firestore.batch();
        operationCount = 0;
      }
    }

    if (operationCount > 0) {
      await batch.commit();
    }
  }

  @override
  Future<void> setMenuItemActive(String itemId, bool isActive) async {
    await _menuCollection.doc(itemId).set({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> deleteMenuItem(String itemId) async {
    final batch = firestore.batch();
    batch.delete(_menuCollection.doc(itemId));

    final totalsSnapshot = await _totalCollection
        .where('itemId', isEqualTo: itemId)
        .get();
    for (final doc in totalsSnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  @override
  Future<Map<String, DailyItemTotal>> fetchDailyTotals(
    DateTime businessDate,
  ) async {
    final dateKey = BusinessDate.dateKey(businessDate);
    final snapshot = await _totalCollection
        .where('dateKey', isEqualTo: dateKey)
        .get();
    return {
      for (final doc in snapshot.docs)
        doc.data()['itemId'] as String: DailyItemTotal.fromMap(
          doc.id,
          doc.data(),
        ),
    };
  }

  @override
  Stream<Map<String, DailyItemTotal>> dailyTotalsStream(
    DateTime businessDate,
  ) {
    final dateKey = BusinessDate.dateKey(businessDate);
    return _totalCollection
        .where('dateKey', isEqualTo: dateKey)
        .snapshots()
        .map((snapshot) {
      return {
        for (final doc in snapshot.docs)
          doc.data()['itemId'] as String: DailyItemTotal.fromMap(
            doc.id,
            doc.data(),
          ),
      };
    });
  }

  @override
  Future<List<DailyItemTotal>> fetchTotalsByMonth(int monthKey) async {
    final snapshot = await _totalCollection
        .where('monthKey', isEqualTo: monthKey)
        .get();
    return snapshot.docs
        .map((doc) => DailyItemTotal.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<List<DailyItemTotal>> fetchTotalsByYear(int yearKey) async {
    final snapshot = await _totalCollection
        .where('yearKey', isEqualTo: yearKey)
        .get();
    return snapshot.docs
        .map((doc) => DailyItemTotal.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<void> upsertDailyTotal({
    required DateTime businessDate,
    required MenuItemModel item,
    required int quantity,
  }) async {
    final docId = BusinessDate.docId(businessDate, item.id);
    final clamped = max(0, quantity);
    final reference = _totalCollection.doc(docId);

    if (clamped == 0) {
      await reference.delete();
      return;
    }

    final total = DailyItemTotal(
      id: docId,
      dateKey: BusinessDate.dateKey(businessDate),
      monthKey: BusinessDate.monthKey(businessDate),
      yearKey: BusinessDate.yearKey(businessDate),
      itemId: item.id,
      itemNameSnapshot: item.name,
      unitSnapshot: item.unit,
      quantity: clamped,
    );
    await reference.set(total.toMap(), SetOptions(merge: true));
  }
}
