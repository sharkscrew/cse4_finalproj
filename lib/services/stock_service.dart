import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../models/inventory_item_model.dart';
import '../models/stock_transaction_model.dart';

class StockService {
  StockService(this._dio);

  final Dio _dio;

  Future<List<InventoryItemModel>> getItems() async {
    final response = await _dio.get(ApiConstants.inventoryItems);
    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => InventoryItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<StockTransactionModel>> getTransactions({
    int? inventoryItemId,
    String? type,
  }) async {
    final response = await _dio.get(
      ApiConstants.stockTransactions,
      queryParameters: {
        if (inventoryItemId != null) 'inventory_item_id': inventoryItemId,
        if (type != null && type.isNotEmpty) 'type': type,
      },
    );

    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => StockTransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<StockTransactionModel> createTransaction(
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post(ApiConstants.stockTransactions, data: data);
    return StockTransactionModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<StockTransactionModel> updateTransaction(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put(
      ApiConstants.stockTransaction(id),
      data: data,
    );
    return StockTransactionModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteTransaction(int id) async {
    await _dio.delete(ApiConstants.stockTransaction(id));
  }
}
