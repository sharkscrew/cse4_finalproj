import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/category_model.dart';

class CategoryDonutChart extends StatelessWidget {
  final List<CategoryStockModel> categories;

  const CategoryDonutChart({super.key, required this.categories});

  static const _colors = [
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFF43F5E),
    Color(0xFF8B5CF6),
  ];

  @override
  Widget build(BuildContext context) {
    final total = categories.fold<int>(0, (sum, c) => sum + c.quantity);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 180.w,
          height: 180.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(180.w, 180.w),
                painter: _DonutPainter(
                  categories: categories,
                  total: total,
                  colors: _colors,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    total.toString(),
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    AppStrings.totalUnits,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: 24.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < categories.length; i++)
                _LegendItem(
                  color: _colors[i % _colors.length],
                  category: categories[i],
                  total: total,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final CategoryStockModel category;
  final int total;

  const _LegendItem({
    required this.color,
    required this.category,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? ((category.quantity / total) * 100).round() : 0;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textPrimary.withValues(alpha: 0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${category.quantity} units · $pct% · ${category.itemCount} item${category.itemCount == 1 ? '' : 's'}',
                  style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<CategoryStockModel> categories;
  final int total;
  final List<Color> colors;

  _DonutPainter({
    required this.categories,
    required this.total,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2;
    final innerR = outerR * 0.65;

    if (total == 0) {
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = outerR - innerR;
      canvas.drawCircle(center, (outerR + innerR) / 2, paint);
      return;
    }

    var startAngle = -math.pi / 2;

    for (var i = 0; i < categories.length; i++) {
      final sweep = (categories[i].quantity / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.fill;

      final path = Path();
      path.moveTo(center.dx, center.dy);
      path.arcTo(
        Rect.fromCircle(center: center, radius: outerR),
        startAngle,
        sweep,
        false,
      );
      path.close();

      canvas.save();
      canvas.clipPath(path);
      canvas.drawCircle(center, outerR, paint);
      canvas.drawCircle(center, innerR, Paint()..color = AppColors.milCard);
      canvas.restore();

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.categories != categories || oldDelegate.total != total;
}
