import 'category_model.dart';

class InventoryItemModel {
  final int id;
  final int categoryId;
  final String itemCode;
  final String name;
  final int quantity;
  final int reorderLevel;
  final String status;
  final String unit;
  final CategoryModel? category;

  const InventoryItemModel({
    required this.id,
    required this.categoryId,
    required this.itemCode,
    required this.name,
    required this.quantity,
    required this.reorderLevel,
    required this.status,
    required this.unit,
    this.category,
  });

  String get categoryName => category?.name ?? '';

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      itemCode: json['item_code'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int? ?? 0,
      reorderLevel: json['reorder_level'] as int? ?? 0,
      status: json['status'] as String? ?? 'available',
      unit: json['unit'] as String? ?? 'pcs',
      category: json['category'] != null
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toCreateJson({
    required int categoryId,
    required String itemCode,
    required String name,
    required int quantity,
    required int reorderLevel,
  }) {
    return {
      'category_id': categoryId,
      'item_code': itemCode,
      'name': name,
      'quantity': quantity,
      'reorder_level': reorderLevel,
    };
  }

  Map<String, dynamic> toUpdateJson({
    int? categoryId,
    String? itemCode,
    String? name,
    int? quantity,
    int? reorderLevel,
  }) {
    return {
      if (categoryId != null) 'category_id': categoryId,
      if (itemCode != null) 'item_code': itemCode,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (reorderLevel != null) 'reorder_level': reorderLevel,
    };
  }
}

class DashboardInventoryItemModel {
  final int id;
  final String itemCode;
  final String name;
  final String? category;
  final int quantity;
  final String status;

  const DashboardInventoryItemModel({
    required this.id,
    required this.itemCode,
    required this.name,
    this.category,
    required this.quantity,
    required this.status,
  });

  factory DashboardInventoryItemModel.fromJson(Map<String, dynamic> json) {
    return DashboardInventoryItemModel(
      id: json['id'] as int,
      itemCode: json['item_code'] as String,
      name: json['name'] as String,
      category: json['category'] as String?,
      quantity: json['quantity'] as int? ?? 0,
      status: json['status'] as String? ?? 'available',
    );
  }
}
