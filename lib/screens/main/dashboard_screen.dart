import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/responsive.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/category_donut_chart.dart';
import '../../widgets/inventory_item_card.dart';
import '../../widgets/mil_panel.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final isDesktop = Responsive.isDesktop(context);
    final crossAxisCount = isDesktop ? 4 : 2;

    return RefreshIndicator(
      color: AppColors.milAccent,
      onRefresh: () async {
        ref.invalidate(dashboardProvider);
        await ref.read(dashboardProvider.future);
      },
      child: dashboardAsync.when(
        loading: () => ListView(
          children: [
            SizedBox(height: 120.h),
            const Center(
              child: CircularProgressIndicator(color: AppColors.milAccent),
            ),
          ],
        ),
        error: (error, _) => ListView(
          children: [
            SizedBox(height: 120.h),
            Center(
              child: Column(
                children: [
                  Text(
                    AppStrings.somethingWentWrong,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  SizedBox(height: 12.h),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(dashboardProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ],
        ),
        data: (summary) {
          return ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              if (summary.inventoryItems.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 80.h),
                  child: Center(
                    child: Text(
                      'No inventory items yet.',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: isDesktop ? 1.5 : 1.2,
                  ),
                  itemCount: summary.inventoryItems.length,
                  itemBuilder: (context, index) {
                    return InventoryItemCard(
                      item: summary.inventoryItems[index],
                    );
                  },
                ),
              if (summary.stockByCategory.isNotEmpty) ...[
                SizedBox(height: 24.h),
                MilPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.stockByCategory,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      CategoryDonutChart(categories: summary.stockByCategory),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
