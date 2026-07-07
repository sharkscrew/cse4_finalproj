import 'inventory_item_model.dart';

class StockTransactionModel {
  final int id;
  final int? inventoryItemId;
  final String type;
  final int quantity;
  final String personnelName;
  final int balanceAfter;
  final DateTime? createdAt;
  final InventoryItemModel? inventoryItem;

  const StockTransactionModel({
    required this.id,
    this.inventoryItemId,
    required this.type,
    required this.quantity,
    required this.personnelName,
    required this.balanceAfter,
    this.createdAt,
    this.inventoryItem,
  });

  factory StockTransactionModel.fromJson(Map<String, dynamic> json) {
    return StockTransactionModel(
      id: json['id'] as int,
      inventoryItemId: json['inventory_item_id'] as int?,
      type: json['type'] as String,
      quantity: json['quantity'] as int? ?? 0,
      personnelName: json['personnel_name'] as String? ?? '',
      balanceAfter: json['balance_after'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      inventoryItem: json['inventory_item'] != null
          ? InventoryItemModel.fromJson(
              json['inventory_item'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inventory_item_id': inventoryItemId,
      'type': type,
      'quantity': quantity,
      'personnel_name': personnelName,
    };
  }
}
