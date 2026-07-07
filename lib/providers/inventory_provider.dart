import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/dio_client.dart';
import '../models/category_model.dart';
import '../models/inventory_item_model.dart';
import '../services/inventory_service.dart';

final inventoryServiceProvider = Provider<InventoryService>((ref) {
  return InventoryService(ref.watch(dioProvider));
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  return ref.watch(inventoryServiceProvider).getCategories();
});

final inventoryItemsProvider =
    FutureProvider.family<List<InventoryItemModel>, String?>((ref, status) async {
  return ref.watch(inventoryServiceProvider).listItems(status: status);
});
