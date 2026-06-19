import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';

class AppBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? textColor;
  final double fontSize;

  const AppBadge({
    super.key,
    required this.label,
    this.color,
    this.textColor,
    this.fontSize = 11,
  });

  static const Map<String, Color> statusColors = {
    'verified': AppColors.success,
    'unverified': AppColors.textHint,
    'pending': AppColors.warning,
    'accepted': AppColors.success,
    'rejected': AppColors.error,
    'cancelled': AppColors.textHint,
    'paid': AppColors.success,
    'refunded': AppColors.info,
    'premium': Color(0xFFFFB800),
    'featured': AppColors.primary,
  };

  factory AppBadge.status(String status) {
    return AppBadge(
      label: status,
      color: statusColors[status.toLowerCase()] ?? AppColors.textHint,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color ?? AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize.sp,
          fontWeight: FontWeight.w600,
          color: textColor ?? color ?? AppColors.primary,
        ),
      ),
    );
  }
}
