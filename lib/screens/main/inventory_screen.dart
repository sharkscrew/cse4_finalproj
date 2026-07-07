import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/toast_helper.dart';
import '../../models/category_model.dart';
import '../../models/inventory_item_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/inventory_item_card.dart';
import '../../widgets/mil_panel.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String? _statusFilter;
  bool _showForm = false;
  bool _isSubmitting = false;

  final _itemCodeController = TextEditingController();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '0');
  final _reorderController = TextEditingController(text: '10');
  int? _selectedCategoryId;

  @override
  void dispose() {
    _itemCodeController.dispose();
    _nameController.dispose();
    _quantityController.dispose();
    _reorderController.dispose();
    super.dispose();
  }

  Future<void> _createItem() async {
    if (_selectedCategoryId == null ||
        _itemCodeController.text.trim().isEmpty ||
        _nameController.text.trim().isEmpty) {
      ToastHelper.showError(context, 'Please fill all required fields');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref.read(inventoryServiceProvider).createItem({
        'category_id': _selectedCategoryId,
        'item_code': _itemCodeController.text.trim(),
        'name': _nameController.text.trim(),
        'quantity': int.tryParse(_quantityController.text) ?? 0,
        'reorder_level': int.tryParse(_reorderController.text) ?? 10,
      });
      ref.invalidate(inventoryItemsProvider);
      ref.invalidate(dashboardProvider);
      if (mounted) {
        ToastHelper.showSuccess(context, 'Item created successfully');
        setState(() => _showForm = false);
        _itemCodeController.clear();
        _nameController.clear();
        _quantityController.text = '0';
        _reorderController.text = '10';
      }
    } catch (_) {
      if (mounted) ToastHelper.showError(context, AppStrings.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteItem(InventoryItemModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.milCard,
        title: const Text('Delete item?'),
        content: Text('Delete ${item.name}?'),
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
      await ref.read(inventoryServiceProvider).deleteItem(item.id);
      ref.invalidate(inventoryItemsProvider);
      ref.invalidate(dashboardProvider);
      ToastHelper.showSuccess(context, 'Item deleted');
    } catch (_) {
      ToastHelper.showError(context, AppStrings.somethingWentWrong);
    }
  }

  Future<void> _editItem(InventoryItemModel item, List<CategoryModel> categories) async {
    final codeCtrl = TextEditingController(text: item.itemCode);
    final nameCtrl = TextEditingController(text: item.name);
    final qtyCtrl = TextEditingController(text: '${item.quantity}');
    final reorderCtrl = TextEditingController(text: '${item.reorderLevel}');
    int? categoryId = item.categoryId;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.milCard,
        title: const Text('Edit item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: categoryId,
                dropdownColor: AppColors.milCard,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => categoryId = v,
              ),
              TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Item code')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number),
              TextField(controller: reorderCtrl, decoration: const InputDecoration(labelText: 'Reorder level'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );

    if (saved != true || categoryId == null || !mounted) return;

    try {
      await ref.read(inventoryServiceProvider).updateItem(item.id, {
        'category_id': categoryId,
        'item_code': codeCtrl.text.trim(),
        'name': nameCtrl.text.trim(),
        'quantity': int.tryParse(qtyCtrl.text) ?? item.quantity,
        'reorder_level': int.tryParse(reorderCtrl.text) ?? item.reorderLevel,
      });
      ref.invalidate(inventoryItemsProvider);
      ref.invalidate(dashboardProvider);
      ToastHelper.showSuccess(context, 'Item updated');
    } catch (_) {
      ToastHelper.showError(context, AppStrings.somethingWentWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(inventoryItemsProvider(_statusFilter));
    final categoriesAsync = ref.watch(categoriesProvider);

    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MilSectionTitle(
              title: AppStrings.inventory,
              subtitle: itemsAsync.maybeWhen(
                data: (items) => '${items.length} item${items.length == 1 ? '' : 's'} total',
                orElse: () => null,
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.black,
                minimumSize: Size(120.w, 40.h),
              ),
              onPressed: () => setState(() => _showForm = !_showForm),
              child: Text(_showForm ? 'Cancel' : AppStrings.addItem),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            MilFilterChip(label: 'All', selected: _statusFilter == null, onTap: () => setState(() => _statusFilter = null)),
            MilFilterChip(label: 'Available', selected: _statusFilter == 'available', onTap: () => setState(() => _statusFilter = 'available')),
            MilFilterChip(label: 'Low stock', selected: _statusFilter == 'low_stock', onTap: () => setState(() => _statusFilter = 'low_stock')),
            MilFilterChip(label: 'Out of stock', selected: _statusFilter == 'out_of_stock', onTap: () => setState(() => _statusFilter = 'out_of_stock')),
          ],
        ),
        if (_showForm) ...[
          SizedBox(height: 16.h),
          MilPanel(
            child: categoriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Text(AppStrings.somethingWentWrong),
              data: (categories) {
                _selectedCategoryId ??= categories.isNotEmpty ? categories.first.id : null;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Add item', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                    SizedBox(height: 16.h),
                    DropdownButtonFormField<int>(
                      value: _selectedCategoryId,
                      dropdownColor: AppColors.milCard,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (v) => setState(() => _selectedCategoryId = v),
                    ),
                    SizedBox(height: 12.h),
                    TextField(controller: _itemCodeController, decoration: const InputDecoration(labelText: 'Item code')),
                    SizedBox(height: 12.h),
                    TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _quantityController, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number)),
                        SizedBox(width: 12.w),
                        Expanded(child: TextField(controller: _reorderController, decoration: const InputDecoration(labelText: 'Reorder level'), keyboardType: TextInputType.number)),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.white, foregroundColor: AppColors.black),
                      onPressed: _isSubmitting ? null : _createItem,
                      child: Text(_isSubmitting ? 'Saving...' : 'Save item'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
        SizedBox(height: 16.h),
        MilPanel(
          padding: EdgeInsets.zero,
          child: itemsAsync.when(
            loading: () => Padding(padding: EdgeInsets.all(24.w), child: const Center(child: CircularProgressIndicator())),
            error: (_, __) => Padding(padding: EdgeInsets.all(24.w), child: Text(AppStrings.somethingWentWrong)),
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(32.w),
                  child: Center(child: Text('No items found.', style: TextStyle(color: AppColors.textMuted))),
                );
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingTextStyle: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
                  dataTextStyle: TextStyle(fontSize: 13.sp, color: AppColors.textPrimary.withValues(alpha: 0.8)),
                  columns: const [
                    DataColumn(label: Text('Code')),
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Category')),
                    DataColumn(label: Text('Qty'), numeric: true),
                    DataColumn(label: Text('Reorder'), numeric: true),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: items.map((item) {
                    return DataRow(cells: [
                      DataCell(Text(item.itemCode, style: const TextStyle(fontFamily: 'monospace', color: AppColors.textMuted))),
                      DataCell(Text(item.name)),
                      DataCell(Text(item.categoryName.isEmpty ? '—' : item.categoryName)),
                      DataCell(Text('${item.quantity}')),
                      DataCell(Text('${item.reorderLevel}')),
                      DataCell(StatusBadge(status: item.status)),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () => categoriesAsync.whenData((cats) => _editItem(item, cats)),
                            child: const Text('Edit'),
                          ),
                          TextButton(
                            onPressed: () => _deleteItem(item),
                            style: TextButton.styleFrom(foregroundColor: AppColors.error),
                            child: const Text('Delete'),
                          ),
                        ],
                      )),
                    ]);
                  }).toList(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
