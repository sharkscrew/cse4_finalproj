import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/responsive.dart';
import '../../providers/auth_provider.dart';

class MilAppHeader extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onNavTap;

  const MilAppHeader({
    super.key,
    required this.currentIndex,
    required this.onNavTap,
  });

  static const _navItems = [
    AppStrings.dashboard,
    AppStrings.inventory,
    AppStrings.stock,
  ];

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authProvider.notifier).logout();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.login,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final isDesktop = Responsive.isDesktop(context);

    return Material(
      color: AppColors.milNav,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.appName,
                  style: TextStyle(
                    fontSize: isDesktop ? 16.sp : 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isDesktop) ...[
                for (var i = 0; i < _navItems.length; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: InkWell(
                      onTap: () => onNavTap(i),
                      child: Text(
                        _navItems[i],
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: currentIndex == i
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: currentIndex == i
                              ? AppColors.milAccentLight
                              : AppColors.textPrimary.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
              ],
              SizedBox(width: 12.w),
              if (user != null)
                Text(
                  user.username,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              SizedBox(width: 12.w),
              OutlinedButton.icon(
                onPressed: () => _logout(context, ref),
                icon: const Icon(Icons.logout, size: 16),
                label: const Text(AppStrings.logout),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  textStyle: TextStyle(fontSize: 13.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
