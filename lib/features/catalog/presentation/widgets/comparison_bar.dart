import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/property.dart';

void showComparisonModal(BuildContext context, List<Property> properties,
    {required void Function(String propertyId) onRemove}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.6),
    builder: (_) => _ComparisonModal(
      properties: properties,
      onClose: () => Navigator.of(context).pop(),
      onRemove: onRemove,
    ),
  );
}

class ComparisonBar extends StatelessWidget {
  final List<Property> properties;
  final VoidCallback? onCompareNow;

  const ComparisonBar({super.key, required this.properties, this.onCompareNow});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusMd.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${properties.length} property selected for comparison',
            style: AppTextStyles.subtitle.copyWith(fontSize: 13.sp),
          ),
          AppSpacing.sm.verticalSpace,
          SizedBox(
            height: 60.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: properties.length,
              itemBuilder: (context, index) {
                final p = properties[index];
                return Container(
                  width: 120.w,
                  margin: EdgeInsets.only(right: AppSpacing.sm.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.horizontal(left: Radius.circular(8.r)),
                        child: Image.network(p.image, width: 40.w, height: 60.h, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 40.w, height: 60.h, color: AppColors.divider,
                            )),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(4.w),
                          child: Text(
                            p.name,
                            style: AppTextStyles.caption,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          AppSpacing.sm.verticalSpace,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _onCompareNow(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r)),
                elevation: 0,
              ),
              child: Text('Compare Now',
                  style: AppTextStyles.button),
            ),
          ),
        ],
      ),
    );
  }

  void _onCompareNow(BuildContext context) {
    if (onCompareNow != null) {
      onCompareNow!();
    } else {
      showComparisonModal(context, properties, onRemove: (_) {});
    }
  }
}

class _ComparisonModal extends StatefulWidget {
  final List<Property> properties;
  final VoidCallback onClose;
  final void Function(String propertyId) onRemove;

  const _ComparisonModal({
    required this.properties,
    required this.onClose,
    required this.onRemove,
  });

  @override
  State<_ComparisonModal> createState() => _ComparisonModalState();
}

class _ComparisonModalState extends State<_ComparisonModal> {
  late List<Property> _properties;

  @override
  void initState() {
    super.initState();
    _properties = List.from(widget.properties);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(16.w),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 32, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildMatrix()),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border(bottom: BorderSide(color: const Color(0xFFF1F5F9))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Side-by-Side Property Comparison Matrix',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              2.verticalSpace,
              Text(
                'Analyze rates, facilities, ratings, and locations to choose the ideal corporate branch.',
                style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B)),
              ),
            ],
          ),
          GestureDetector(
            onTap: widget.onClose,
            child: Container(
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Icon(Icons.close, size: 16.w, color: const Color(0xFF64748B)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatrix() {
    if (_properties.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('\uD83D\uDCCB', style: TextStyle(fontSize: 32.sp)),
            8.verticalSpace,
            Text(
              'No properties selected for comparison',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
            ),
            4.verticalSpace,
            Text(
              'Toggle the compare checkbox icon on any property card to select them here.',
              style: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        height: 480.h,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 160.h),
                  ...['Country / City', 'Category / Type', 'Valuation Price', 'Seating Cap', 'Quality Rating', 'Core Amenities'].map((label) {
                    final isLast = label == 'Core Amenities';
                    return Container(
                      height: isLast ? 96.h : 40.h,
                      padding: EdgeInsets.symmetric(vertical: isLast ? 12.h : 0),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF94A3B8),
                          letterSpacing: 1,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            16.horizontalSpace,
            ..._properties.map((prop) {
              final isIndia = prop.country == 'India';
              final currency = isIndia ? '\u20B9' : '\$';
              return _buildPropertyColumn(prop, currency, isIndia: isIndia);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyColumn(Property prop, String currency, {bool isIndia = true}) {
    return Container(
      width: 180.w,
      margin: EdgeInsets.only(right: 12.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.network(
                      prop.image,
                      width: double.infinity,
                      height: 80.h,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 80.h, color: const Color(0xFFF1F5F9),
                      ),
                    ),
                  ),
                  8.verticalSpace,
                  Text(
                    prop.name,
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              Positioned(
                top: 0, right: 0,
                child: Tooltip(
                  message: 'Remove from comparison',
                  child: GestureDetector(
                    onTap: () {
                      widget.onRemove(prop.id);
                      setState(() => _properties.removeWhere((p) => p.id == prop.id));
                      if (_properties.isEmpty) widget.onClose();
                    },
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Icon(Icons.close, size: 10.w, color: const Color(0xFF94A3B8)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          16.verticalSpace,
          SizedBox(
            height: 40.h,
            child: Row(
              children: [
                Text(prop.country == 'USA' ? '\uD83C\uDDFA\uD83C\uDDF8' : '\uD83C\uDDEE\uD83C\uDDF3', style: TextStyle(fontSize: 14.sp)),
                4.horizontalSpace,
                Expanded(
                  child: Text(
                    '${prop.area.isNotEmpty ? '${prop.area}, ' : ''}${prop.city}',
                    style: TextStyle(fontSize: 11.sp, color: const Color(0xFF475569)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: const Color(0xFFF1F5F9), height: 1),
          4.verticalSpace,
          SizedBox(
            height: 36.h,
            child: Text(
              '${prop.category.value.replaceAll('_', ' ')} (${prop.subtype})',
              style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B)),
            ),
          ),
          Divider(color: const Color(0xFFF1F5F9), height: 1),
          4.verticalSpace,
          SizedBox(
            height: 36.h,
            child: Text(
              '$currency${_formatPrice(prop.price, isIndia: isIndia)}',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF047857)),
            ),
          ),
          Divider(color: const Color(0xFFF1F5F9), height: 1),
          4.verticalSpace,
          SizedBox(
            height: 36.h,
            child: Text(
              prop.seatingCapacity != null ? '${prop.seatingCapacity} Workspace Seats' : 'Full Building/Plot',
              style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B)),
            ),
          ),
          Divider(color: const Color(0xFFF1F5F9), height: 1),
          4.verticalSpace,
          SizedBox(
            height: 36.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, size: 12.w, color: const Color(0xFFD97706)),
                  4.horizontalSpace,
                  Text(
                    prop.rating.toStringAsFixed(1),
                    style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFFD97706)),
                  ),
                ],
              ),
            ),
          ),
          Divider(color: const Color(0xFFF1F5F9), height: 1),
          8.verticalSpace,
          Expanded(
            child: Wrap(
              spacing: 4.w,
              runSpacing: 4.h,
              children: prop.amenities.map((am) => Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  am,
                  style: TextStyle(fontSize: 8.sp, color: const Color(0xFF475569)),
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price, {bool isIndia = true}) {
    if (isIndia) {
      if (price >= 10000000) return '${(price / 10000000).toStringAsFixed(2)} Cr';
      if (price >= 100000) return '${(price / 100000).toStringAsFixed(2)} L';
      return price.toInt().toString();
    }
    if (price >= 1000000) return '${(price / 1000000).toStringAsFixed(2)}M';
    if (price >= 1000) return '${(price / 1000).toStringAsFixed(1)}K';
    return price.toInt().toString();
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.r)),
        border: Border(top: BorderSide(color: const Color(0xFFF1F5F9))),
      ),
      child: Center(
        child: Text(
          'VSP Coworking Hub \u2022 Standard Platform Comparison Tool',
          style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
        ),
      ),
    );
  }
}
