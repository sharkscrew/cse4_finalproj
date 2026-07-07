import 'category_model.dart';
import 'inventory_item_model.dart';
import 'stock_transaction_model.dart';

class DashboardSummaryModel {
  final int totalItems;
  final int lowStockCount;
  final List<DashboardInventoryItemModel> inventoryItems;
  final int totalQuantity;
  final List<StockTransactionModel> recentTransactions;
  final List<CategoryStockModel> stockByCategory;

  const DashboardSummaryModel({
    required this.totalItems,
    required this.lowStockCount,
    required this.inventoryItems,
    required this.totalQuantity,
    required this.recentTransactions,
    required this.stockByCategory,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalItems: json['total_items'] as int? ?? 0,
      lowStockCount: json['low_stock_count'] as int? ?? 0,
      inventoryItems: (json['inventory_items'] as List<dynamic>? ?? [])
          .map(
            (e) => DashboardInventoryItemModel.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
      totalQuantity: json['total_quantity'] as int? ?? 0,
      recentTransactions: (json['recent_transactions'] as List<dynamic>? ?? [])
          .map(
            (e) => StockTransactionModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      stockByCategory: (json['stock_by_category'] as List<dynamic>? ?? [])
          .map(
            (e) => CategoryStockModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
