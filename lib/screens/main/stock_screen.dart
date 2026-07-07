import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/toast_helper.dart';
import '../../models/inventory_item_model.dart';
import '../../models/stock_transaction_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/stock_provider.dart';
import '../../widgets/inventory_item_card.dart';
import '../../widgets/mil_panel.dart';

class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  final _quantityController = TextEditingController();
  final _personnelController = TextEditingController();
  int? _selectedItemId;
  String _selectedType = 'receive';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _personnelController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedItemId == null ||
        _quantityController.text.isEmpty ||
        _personnelController.text.trim().isEmpty) {
      ToastHelper.showError(context, 'Please fill all required fields');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref.read(stockServiceProvider).createTransaction({
        'inventory_item_id': _selectedItemId,
        'type': _selectedType,
        'quantity': int.parse(_quantityController.text),
        'personnel_name': _personnelController.text.trim(),
      });
      ref.invalidate(stockTransactionsProvider);
      ref.invalidate(stockItemsProvider);
      ref.invalidate(dashboardProvider);
      if (mounted) {
        ToastHelper.showSuccess(context, 'Stock recorded successfully');
        _quantityController.clear();
        _personnelController.clear();
      }
    } catch (_) {
      if (mounted) ToastHelper.showError(context, AppStrings.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteTransaction(StockTransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.milCard,
        title: const Text('Delete transaction?'),
        content: Text('Delete ${tx.type} record?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(stockServiceProvider).deleteTransaction(tx.id);
      ref.invalidate(stockTransactionsProvider);
      ref.invalidate(stockItemsProvider);
      ref.invalidate(dashboardProvider);
      ToastHelper.showSuccess(context, 'Transaction deleted');
    } catch (_) {
      ToastHelper.showError(context, AppStrings.somethingWentWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(stockItemsProvider);
    final transactionsAsync = ref.watch(stockTransactionsProvider);

    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        const MilSectionTitle(
          title: 'Stock In / Out',
          subtitle: 'Digital audit trail with personnel name and balance after each movement.',
        ),
        SizedBox(height: 16.h),
        MilPanel(
          child: itemsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Text(AppStrings.somethingWentWrong),
            data: (items) {
              _selectedItemId ??= items.isNotEmpty ? items.first.id : null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.recordMovement,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  DropdownButtonFormField<int>(
                    value: _selectedItemId,
                    dropdownColor: AppColors.milCard,
                    decoration: const InputDecoration(labelText: 'Item'),
                    items: items
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.id,
                            child: Text('${item.itemCode} — ${item.name} (qty: ${item.quantity})'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedItemId = v),
                  ),
                  SizedBox(height: 12.h),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    dropdownColor: AppColors.milCard,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(value: 'receive', child: Text('Receive')),
                      DropdownMenuItem(value: 'issue', child: Text('Issue')),
                      DropdownMenuItem(value: 'return', child: Text('Return')),
                      DropdownMenuItem(value: 'adjustment', child: Text('Adjustment')),
                    ],
                    onChanged: (v) => setState(() => _selectedType = v ?? 'receive'),
                  ),
                  SizedBox(height: 12.h),
                  TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                  ),
                  SizedBox(height: 12.h),
                  TextField(
                    controller: _personnelController,
                    decoration: const InputDecoration(labelText: 'Personnel name'),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.black,
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: Text(_isSubmitting ? 'Recording…' : 'Record movement'),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: 16.h),
        MilPanel(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                child: Text(
                  AppStrings.transactionHistory,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              transactionsAsync.when(
                loading: () => Padding(
                  padding: EdgeInsets.all(24.w),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Text(AppStrings.somethingWentWrong),
                ),
                data: (transactions) {
                  if (transactions.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.all(32.w),
                      child: Center(
                        child: Text(
                          'No transactions yet.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    );
                  }

                  final dateFmt = DateFormat('MMM d, HH:mm');

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingTextStyle: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
                      dataTextStyle: TextStyle(fontSize: 13.sp, color: AppColors.textPrimary.withValues(alpha: 0.8)),
                      columns: const [
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Item')),
                        DataColumn(label: Text('Type')),
                        DataColumn(label: Text('Qty'), numeric: true),
                        DataColumn(label: Text('Personnel')),
                        DataColumn(label: Text('Balance'), numeric: true),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: transactions.map((tx) {
                        return DataRow(cells: [
                          DataCell(Text(
                            tx.createdAt != null ? dateFmt.format(tx.createdAt!.toLocal()) : '—',
                          )),
                          DataCell(Text(tx.inventoryItem?.name ?? '—')),
                          DataCell(TypeBadge(type: tx.type)),
                          DataCell(Text('${tx.quantity}')),
                          DataCell(Text(tx.personnelName)),
                          DataCell(Text('${tx.balanceAfter}')),
                          DataCell(
                            TextButton(
                              onPressed: () => _deleteTransaction(tx),
                              style: TextButton.styleFrom(foregroundColor: AppColors.error),
                              child: const Text('Delete'),
                            ),
                          ),
                        ]);
                      }).toList(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
