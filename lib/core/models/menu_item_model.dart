import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItemModel {
  const MenuItemModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.isActive,
    required this.sortOrder,
    required this.category,
    this.searchName,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String unit;
  final bool isActive;
  final int sortOrder;
  final String category;
  final String? searchName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory MenuItemModel.create({
    required String id,
    required String name,
    required String unit,
    required int sortOrder,
    String? category,
  }) {
    final now = DateTime.now();
    return MenuItemModel(
      id: id,
      name: name.trim(),
      unit: '',
      isActive: true,
      sortOrder: sortOrder,
      category: category ?? 'Khác',
      searchName: name.trim().toLowerCase(),
      createdAt: now,
      updatedAt: now,
    );
  }

  factory MenuItemModel.fromMap(String id, Map<String, dynamic> map) {
    return MenuItemModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      unit: '',
      isActive: (map['isActive'] as bool?) ?? true,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      category: (map['category'] as String?) ?? 'Khác',
      searchName: map['searchName'] as String?,
      createdAt: _readDate(map['createdAt']),
      updatedAt: _readDate(map['updatedAt']),
    );
  }

  MenuItemModel copyWith({
    String? id,
    String? name,
    String? unit,
    bool? isActive,
    int? sortOrder,
    String? category,
    String? searchName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
      category: category ?? this.category,
      searchName: searchName ?? this.searchName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'unit': unit,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'category': category,
      'searchName': (searchName ?? name).toLowerCase(),
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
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
