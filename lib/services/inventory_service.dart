import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../models/category_model.dart';
import '../models/inventory_item_model.dart';

class InventoryService {
  InventoryService(this._dio);

  final Dio _dio;

  Future<List<InventoryItemModel>> listItems({
    String? search,
    String? status,
    int? categoryId,
  }) async {
    final response = await _dio.get(
      ApiConstants.inventoryItems,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (categoryId != null) 'category_id': categoryId,
      },
    );

    final data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => InventoryItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await _dio.get(ApiConstants.categories);
    final data = response.data as List<dynamic>;
    return data
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<InventoryItemModel> createItem(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiConstants.inventoryItems, data: data);
    return InventoryItemModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<InventoryItemModel> updateItem(int id, Map<String, dynamic> data) async {
    final response = await _dio.put(ApiConstants.inventoryItem(id), data: data);
    return InventoryItemModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteItem(int id) async {
    await _dio.delete(ApiConstants.inventoryItem(id));
  }
}
