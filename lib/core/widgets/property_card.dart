import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';
import '../../features/catalog/domain/entities/property.dart';

class PropertyCard extends StatelessWidget {
  final Property property;
  final bool isFavorite;
  final bool isCompared;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onCompareToggle;

  const PropertyCard({
    super.key,
    required this.property,
    required this.isFavorite,
    required this.isCompared,
    required this.onTap,
    required this.onFavoriteToggle,
    required this.onCompareToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg.r),
          color: AppColors.card,
          border: Border.all(
            color: isCompared ? AppColors.primary : AppColors.border,
            width: isCompared ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusLg.r),
                ),
                child: Stack(
                  children: [
                    Image.network(
                      property.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.divider,
                        child: Icon(
                          Icons.image_outlined,
                          color: AppColors.textHint,
                          size: 32.w,
                        ),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black26],
                        ),
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.sm.h,
                      left: AppSpacing.sm.w,
                      child: Row(
                        children: [
                          if (property.isFeatured)
                            _buildBadge('Featured', AppColors.info),
                          if (property.isPremium) ...[
                            SizedBox(width: 4.w),
                            _buildBadge('Premium', AppColors.accent),
                          ],
                          if (property.isVerified) ...[
                            SizedBox(width: 4.w),
                            _buildBadge('Verified', AppColors.success),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.sm.h,
                      right: AppSpacing.sm.w,
                      child: GestureDetector(
                        onTap: onFavoriteToggle,
                        child: Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18.w,
                            color: isFavorite
                                ? AppColors.error
                                : AppColors.textHint,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: AppSpacing.sm.h,
                      right: AppSpacing.sm.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          property.subtype,
                          style: GoogleFonts.inter(
                            fontSize: 10.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.name,
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12.w,
                          color: AppColors.textHint,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            '${property.area.isNotEmpty ? '${property.area}, ' : ''}${property.city}',
                            style: GoogleFonts.inter(
                              fontSize: 11.sp,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 14.w,
                          color: AppColors.warning,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          property.rating.toString(),
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '(${property.reviewsCount})',
                          style: GoogleFonts.inter(
                            fontSize: 10.sp,
                            color: AppColors.textHint,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: onCompareToggle,
                          child: Icon(
                            isCompared
                                ? Icons.compare_arrows_rounded
                                : Icons.compare_arrows_outlined,
                            size: 18.w,
                            color: isCompared
                                ? AppColors.primary
                                : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Text(
                          Formatters.formatPrice(
                            property.price,
                            property.country,
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            _priceSuffix(property),
                            style: GoogleFonts.inter(
                              fontSize: 10.sp,
                              color: AppColors.textHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(6.r),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 9.sp,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  String _priceSuffix(Property p) {
    switch (p.category.value) {
      case 'coworking':
        return '/slot';
      case 'rent_commercial':
        return '/mo';
      default:
        return '';
    }
  }
}
