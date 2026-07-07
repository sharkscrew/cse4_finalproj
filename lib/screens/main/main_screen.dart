import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/responsive.dart';
import '../../widgets/mil_app_header.dart';
import 'dashboard_screen.dart';
import 'inventory_screen.dart';
import 'stock_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _currentIndex = 0;

  final _screens = const [
    DashboardScreen(),
    InventoryScreen(),
    StockScreen(),
  ];

  static const _navLabels = [
    AppStrings.dashboard,
    AppStrings.inventory,
    AppStrings.stock,
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.milBg,
      body: Column(
        children: [
          MilAppHeader(
            currentIndex: _currentIndex,
            onNavTap: (index) => setState(() => _currentIndex = index),
          ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
          ),
          if (!isDesktop)
            Container(
              decoration: const BoxDecoration(
                color: AppColors.milNav,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    for (var i = 0; i < _navLabels.length; i++)
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _currentIndex = i),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  i == 0
                                      ? Icons.dashboard_outlined
                                      : i == 1
                                          ? Icons.inventory_2_outlined
                                          : Icons.swap_horiz,
                                  size: 22.sp,
                                  color: _currentIndex == i
                                      ? AppColors.milAccentLight
                                      : AppColors.textPrimary.withValues(alpha: 0.5),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  _navLabels[i],
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: _currentIndex == i
                                        ? AppColors.milAccentLight
                                        : AppColors.textPrimary.withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
