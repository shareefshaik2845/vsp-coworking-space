import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import '../../features/catalog/domain/entities/property.dart';

class PropertyCard extends StatelessWidget {
  final Property property;
  final bool isFavorite;
  final bool isCompared;
  final bool isOwnListing;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onCompareToggle;

  const PropertyCard({
    super.key,
    required this.property,
    required this.isFavorite,
    required this.isCompared,
    this.isOwnListing = false,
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
          borderRadius: BorderRadius.circular(16.r),
          color: AppColors.card,
          border: Border.all(
            color: isCompared ? AppColors.primary : AppColors.border.withValues(alpha: 0.8),
            width: isCompared ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(15.r)),
                child: Stack(
                  children: [
                    Image.network(
                      property.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.divider,
                        child: Icon(Icons.image_outlined, color: AppColors.textHint, size: 32.w),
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
                      top: 8.h,
                      left: 8.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (property.isBooked)
                            _buildBadge('Booked', const Color(0xFFE11D48)),
                          if (property.isVerified)
                            Padding(
                              padding: EdgeInsets.only(top: property.isBooked ? 4.h : 0),
                              child: _buildBadge('Verified', AppColors.success),
                            ),
                          if (property.isPremium) ...[
                            SizedBox(height: 4.h),
                            _buildBadge('Premium', AppColors.accent),
                          ],
                          if (isOwnListing) ...[
                            SizedBox(height: 4.h),
                            _buildBadge('My Listing', const Color(0xFF4F46E5)),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: GestureDetector(
                        onTap: onFavoriteToggle,
                        child: Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 16.w,
                            color: isFavorite ? AppColors.accent : AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8.h,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          property.subtype,
                          style: TextStyle(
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
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.name,
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: 13.sp),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    4.verticalSpace,
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 12.w, color: AppColors.textTertiary),
                        4.horizontalSpace,
                        Expanded(
                          child: Text(
                            '${property.area.isNotEmpty ? '${property.area}, ' : ''}${property.city}',
                            style: AppTextStyles.small.copyWith(fontSize: 11.sp),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    4.verticalSpace,
                    Row(
                      children: [
                        Icon(Icons.star_rounded, size: 14.w, color: AppColors.warning),
                        4.horizontalSpace,
                        Text(
                          property.rating.toString(),
                          style: AppTextStyles.small.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        4.horizontalSpace,
                        Text(
                          '(${property.reviewsCount})',
                          style: AppTextStyles.small.copyWith(fontSize: 10.sp),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: onCompareToggle,
                          child: Icon(
                            isCompared ? Icons.compare_arrows_rounded : Icons.compare_arrows_outlined,
                            size: 18.w,
                            color: isCompared ? AppColors.primary : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    6.verticalSpace,
                    Row(
                      children: [
                        Text(
                          Formatters.formatPrice(property.price, property.country),
                          style: AppTextStyles.priceSmall,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          _priceSuffix(property),
                          style: AppTextStyles.small.copyWith(fontSize: 10.sp),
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
      ),
      child: Text(
        label,
        style: TextStyle(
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
