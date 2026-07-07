import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/dio_client.dart';
import '../models/inventory_item_model.dart';
import '../models/stock_transaction_model.dart';
import '../services/stock_service.dart';

final stockServiceProvider = Provider<StockService>((ref) {
  return StockService(ref.watch(dioProvider));
});

final stockItemsProvider = FutureProvider<List<InventoryItemModel>>((ref) async {
  return ref.watch(stockServiceProvider).getItems();
});

final stockTransactionsProvider =
    FutureProvider<List<StockTransactionModel>>((ref) async {
  return ref.watch(stockServiceProvider).getTransactions();
});
