import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../catalog/domain/entities/property.dart';
import '../../../catalog/domain/entities/property_category.dart';
import '../../../booking/domain/entities/booking.dart';
import '../../../booking/presentation/bloc/booking_bloc.dart';

class PropertyDetailsPage extends StatefulWidget {
  final Property property;

  const PropertyDetailsPage({super.key, required this.property});

  @override
  State<PropertyDetailsPage> createState() => _PropertyDetailsPageState();
}

class _PropertyDetailsPageState extends State<PropertyDetailsPage> {
  int _activeImageIndex = 0;

  bool get _isBuyProperty =>
      widget.property.category == PropertyCategory.buyResidential ||
      widget.property.category == PropertyCategory.buyCommercial;

  String _selectedDate = '2026-06-20';
  String _selectedDuration = 'daily';
  String _selectedSlot = '09:00 AM - 10:00 AM';

  final List<Map<String, String>> _calendarDates = [
    {'date': '2026-06-18', 'label': '18 Jun', 'status': 'Available'},
    {'date': '2026-06-19', 'label': '19 Jun', 'status': 'Limited'},
    {'date': '2026-06-20', 'label': '20 Jun', 'status': 'Available'},
    {'date': '2026-06-21', 'label': '21 Jun', 'status': 'Blocked'},
    {'date': '2026-06-22', 'label': '22 Jun', 'status': 'Available'},
  ];

  final List<Map<String, String>> _slotsConfig = [
    {'value': '09:00 AM - 10:00 AM', 'label': '09:00 AM - 10:00 AM', 'status': 'Available'},
    {'value': '10:00 AM - 11:00 AM', 'label': '10:00 AM - 11:00 AM', 'status': 'Available'},
    {'value': '11:00 AM - 12:00 PM', 'label': '11:00 AM - 12:00 PM', 'status': 'Booked'},
    {'value': '12:00 PM - 01:00 PM', 'label': '12:00 PM - 01:00 PM', 'status': 'Available'},
    {'value': '01:00 PM - 02:00 PM', 'label': '01:00 PM - 02:00 PM', 'status': 'Blocked'},
    {'value': '02:00 PM - 04:00 PM', 'label': '02:00 PM - 04:00 PM', 'status': 'Available'},
    {'value': 'Full Day', 'label': 'Full Day Access', 'status': 'Available'},
  ];

  String _inquiryType = 'site_visit';
  String _inquiryMessage = '';
  bool _submittingInquiry = false;
  bool _inquirySuccess = false;

  double get _rawSubtotal {
    final p = widget.property.price;
    if (_isBuyProperty) return p;
    switch (_selectedDuration) {
      case 'hourly': return p / 10;
      case 'daily': return p;
      case 'weekly': return p * 5.5;
      case 'monthly': return p * 22;
      default: return p;
    }
  }

  double get _discountAmount {
    return 0;
  }

  double get _subtotal => _rawSubtotal - _discountAmount;
  double get _taxes => (_subtotal * 0.18).roundToDouble();
  double get _totalAmount => _subtotal + _taxes;

  bool get _isUSD => widget.property.country == 'USA';
  String get _currencySymbol => _isUSD ? '\$' : '₹';

  void _handleProceedBooking() {
    _showPaymentModal(context);
  }

  void _handleInquirySubmit() {
    setState(() => _submittingInquiry = true);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() {
        _submittingInquiry = false;
        _inquirySuccess = true;
      });
    });
  }

  void _showPaymentModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      builder: (_) => _BookingSummaryModal(
        property: widget.property,
        bookingConfig: BookingConfig(
          duration: _isBuyProperty ? 'one_time_buy' : _selectedDuration,
          date: _selectedDate,
          timeSlot: _selectedDuration == 'hourly' ? _selectedSlot : 'Full Day Duration',
          subtotal: _subtotal,
          taxes: _taxes,
          totalAmount: _totalAmount,
        ),
        onPaymentSuccess: (method) {
          Navigator.pop(context);
          final bookingId = Formatters.generateRandomId(length: 6);
          final booking = Booking(
            id: 'VSP-${_isBuyProperty ? 'INQ' : 'BOOK'}-$bookingId',
            propertyId: widget.property.id,
            propertyName: widget.property.name,
            propertyImage: widget.property.image,
            propertyAddress: widget.property.address,
            userId: 'user1',
            userName: 'Current User',
            userPhone: '+1 555-0001',
            userEmail: 'user@example.com',
            date: _selectedDate,
            timeSlot: _selectedSlot,
            duration: _selectedDuration,
            subtotal: _subtotal,
            taxes: _taxes,
            totalAmount: _totalAmount,
            status: BookingStatus.accepted,
            paymentMethod: method == 'UPI' ? PaymentMethod.upi :
                method == 'Credit Card' ? PaymentMethod.creditCard :
                method == 'Debit Card' ? PaymentMethod.debitCard :
                PaymentMethod.netBanking,
            paymentStatus: PaymentStatus.paid,
            bookingDate: DateTime.now().toIso8601String().split('T').first,
            qrCodeValue: Formatters.formatQrCode(widget.property.id, bookingId),
          );

          context.read<BookingBloc>().add(BookingCreate(booking: booking));

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => _BookingConfirmationScreen(
                booking: booking,
                property: widget.property,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final property = widget.property;
    final images = property.images.isEmpty ? [property.image] : property.images;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.responsivePadding(context).w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBackButton(context),
              Responsive.spacingM.verticalSpace,
              _buildImageGallery(images),
              Responsive.spacingL.verticalSpace,
              _buildDescriptionCard(property),
              Responsive.spacingM.verticalSpace,
              _buildAmenitiesCard(property),
              Responsive.spacingM.verticalSpace,
              _buildOwnerCard(property),
              Responsive.spacingM.verticalSpace,
              if (_isBuyProperty) _buildInquiryForm(property) else _buildBookingForm(property),
              80.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(CupertinoIcons.back, size: 16.w, color: AppColors.textSecondary),
            ),
            SizedBox(width: AppSpacing.sm.w),
            Text(
              'Back',
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery(List<String> images) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: SizedBox(
              height: Responsive.imageHeight(context).h,
              width: double.infinity,
              child: Stack(
                children: [
                  Image.network(
                    images[_activeImageIndex],
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFF1F5F9),
                      child: Icon(Icons.image, size: 48.w, color: const Color(0xFF94A3B8)),
                    ),
                  ),
                  Positioned(
                    bottom: 12.h,
                    left: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        _isUSD ? 'Austin & Michigan Portfolio' : 'Metropolitan Premium Tier',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (images.length > 1) ...[
            12.verticalSpace,
            SizedBox(
              height: Responsive.isMobile(context) ? 60.h : 72.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => 8.horizontalSpace,
                itemBuilder: (context, index) {
                  final isActive = index == _activeImageIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _activeImageIndex = index),
                    child: Container(
                      width: 96.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: isActive ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
                          width: isActive ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7.r),
                        child: Image.network(
                          images[index],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) => Container(
                            color: const Color(0xFFF1F5F9),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(Property property) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm.w,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  property.category.value.replaceAll('_', ' '),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  property.subtype,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.md.verticalSpace,
          Text(
            property.name,
            style: AppTextStyles.title,
          ),
          AppSpacing.sm.verticalSpace,
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 15.w, color: AppColors.primary),
              SizedBox(width: AppSpacing.xs.w),
              Expanded(
                child: Text(
                  '${property.address}, ${property.area.isNotEmpty ? '${property.area}, ' : ''}${property.city}, ${property.state}',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          AppSpacing.md.verticalSpace,
          Text(
            property.description,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesCard(Property property) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amenities & Facilities',
            style: AppTextStyles.subtitle,
          ),
          AppSpacing.sm.verticalSpace,
          Divider(color: AppColors.divider),
          AppSpacing.sm.verticalSpace,
          Wrap(
            spacing: AppSpacing.sm.w,
            runSpacing: AppSpacing.sm.h,
            children: property.amenities.map((amenity) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_box, size: 14.w, color: AppColors.success),
                    SizedBox(width: AppSpacing.xs.w),
                    Text(
                      amenity,
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerCard(Property property) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Direct Listing Owner / Advisor',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          12.verticalSpace,
          Divider(color: const Color(0xFFF1F5F9)),
          12.verticalSpace,
          Row(
            children: [
              CircleAvatar(
                radius: 22.w,
                backgroundColor: const Color(0xFF6366F1),
                child: Text(
                  property.ownerName.isNotEmpty ? property.ownerName[0].toUpperCase() : '?',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.ownerName,
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                    ),
                    2.verticalSpace,
                    Text(
                      property.ownerEmail,
                      style: TextStyle(fontSize: 11.sp, color: const Color(0xFF6366F1)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          12.verticalSpace,
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.phone, size: 14.w, color: const Color(0xFF6366F1)),
                  label: Text('Call Adv', style: TextStyle(fontSize: 12.sp, color: const Color(0xFF334155))),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    side: BorderSide(color: const Color(0xFFE2E8F0)),
                  ),
                ),
              ),
              8.horizontalSpace,
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.email_outlined, size: 14.w, color: const Color(0xFF6366F1)),
                  label: Text('Email Owner', style: TextStyle(fontSize: 12.sp, color: const Color(0xFF334155))),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    side: BorderSide(color: const Color(0xFFE2E8F0)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInquiryForm(Property property) {
    return Container(
      padding: EdgeInsets.all(Responsive.padding(context).w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Responsive.isMobile(context) ? 16.r : 24.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              'Direct Sales Offer',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF059669),
                letterSpacing: 0.5,
              ),
            ),
          ),
          8.verticalSpace,
          Text(
            'Inquire & Schedule Site Visit',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          16.verticalSpace,
          if (_inquirySuccess)
            _buildInquirySuccess()
          else ...[
            _buildDateField(),
            16.verticalSpace,
            _buildInquiryTypeSelector(),
            16.verticalSpace,
            _buildInquiryMessageField(),
            16.verticalSpace,
            _buildPricingPreview(property),
            16.verticalSpace,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submittingInquiry ? null : _handleInquirySubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  elevation: 0,
                ),
                child: _submittingInquiry
                    ? SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: CircularProgressIndicator(strokeWidth: 2.w, color: Colors.white),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.send, size: 14.w),
                          8.horizontalSpace,
                          Text('Submit Official Inquiry Interest', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
                        ],
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInquirySuccess() {
    return Column(
      children: [
        Container(
          width: 48.w,
          height: 48.w,
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check, color: const Color(0xFF059669), size: 24.w),
        ),
        12.verticalSpace,
        Text(
          'Inquiry Lead Logged Successfully',
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
        ),
        8.verticalSpace,
        Text(
          'Our relationship architect will call you on your registered cell number to arrange the site inspection.',
          style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B)),
          textAlign: TextAlign.center,
        ),
        16.verticalSpace,
        TextButton(
          onPressed: () => setState(() {
            _inquirySuccess = false;
            _inquiryMessage = '';
          }),
          child: Text('Submit Another Query', style: TextStyle(fontSize: 12.sp)),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preferred Date of Site Visit',
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
        ),
        8.verticalSpace,
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 14.w, color: const Color(0xFF94A3B8)),
              8.horizontalSpace,
              Expanded(
                child: TextField(
                  readOnly: true,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: _selectedDate,
                    hintStyle: TextStyle(fontSize: 12.sp, color: const Color(0xFF1E293B)),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                  ),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (date != null) {
                      setState(() {
                        _selectedDate = date.toIso8601String().split('T').first;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInquiryTypeSelector() {
    final types = [
      {'key': 'site_visit', 'label': 'Site Inspection'},
      {'key': 'pricing', 'label': 'Brochure / Pricing'},
      {'key': 'negotiation', 'label': 'Bid Negotiation'},
      {'key': 'general', 'label': 'General Info'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nature of Inquiry',
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
        ),
        8.verticalSpace,
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: types.map((t) {
            final isSelected = _inquiryType == t['key'];
            return GestureDetector(
              onTap: () => setState(() => _inquiryType = t['key']!),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Text(
                  t['label']!,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInquiryMessageField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Message for Seller',
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
        ),
        8.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            maxLines: 3,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Say something about your business needs or timing suitability...',
              hintStyle: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8)),
              contentPadding: EdgeInsets.all(12.w),
            ),
            onChanged: (v) => _inquiryMessage = v,
          ),
        ),
      ],
    );
  }

  Widget _buildPricingPreview(Property property) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Lump-sum Quote:', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
              Text(
                '$_currencySymbol${_formatPrice(property.price)}',
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          4.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Registration taxes:', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
              Text('Included on request', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF6366F1))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingForm(Property property) {
    return Container(
      padding: EdgeInsets.all(Responsive.padding(context).w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Responsive.isMobile(context) ? 16.r : 24.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              'Instant Scheduling Engine',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4F46E5),
                letterSpacing: 0.5,
              ),
            ),
          ),
          8.verticalSpace,
          Text(
            'Book Workspace Slot',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
          ),
          16.verticalSpace,
          _buildCalendarSelector(),
          16.verticalSpace,
          _buildDurationSelector(),
          if (_selectedDuration == 'hourly') ...[
            16.verticalSpace,
            _buildSlotSelector(),
          ],
          16.verticalSpace,
          _buildInvoiceSummary(),
          16.verticalSpace,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _handleProceedBooking,
              icon: const Icon(Icons.arrow_forward, size: 14),
              label: Text(
                'Lock Slot & Proceed to Pay',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 4,
                shadowColor: const Color(0xFF6366F1).withValues(alpha: 0.3),
              ),
            ),
          ),
          12.verticalSpace,
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFEFF6FF).withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, size: 14.w, color: const Color(0xFF3B82F6)),
                8.horizontalSpace,
                Expanded(
                  child: Text(
                    'Instant reschedule or full Cancellation refunds up to 24 hours prior allowed under VSP assurance policy.',
                    style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '1. Choice Date Calendar',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
            ),
            Text(
              _selectedDate,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF6366F1)),
            ),
          ],
        ),
        8.verticalSpace,
        Row(
          children: _calendarDates.map((item) {
            final isSelected = _selectedDate == item['date'];
            final isBlocked = item['status'] == 'Blocked';
            return Expanded(
              child: GestureDetector(
                onTap: isBlocked ? null : () => setState(() => _selectedDate = item['date']!),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF6366F1) :
                        isBlocked ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF6366F1) :
                          isBlocked ? const Color(0xFFE2E8F0) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        item['label']!,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white :
                              isBlocked ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                        ),
                      ),
                      2.verticalSpace,
                      Text(
                        isBlocked ? 'Blocked' : 'Slots',
                        style: TextStyle(
                          fontSize: 8.sp,
                          color: isSelected ? Colors.white70 : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDurationSelector() {
    final durations = [
      {'key': 'hourly', 'label': 'Hourly'},
      {'key': 'daily', 'label': 'Daily'},
      {'key': 'weekly', 'label': 'Weekly'},
      {'key': 'monthly', 'label': 'Monthly'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '2. Select Rental Cycle',
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
        ),
        8.verticalSpace,
        Row(
          children: durations.map((d) {
            final isSelected = _selectedDuration == d['key'];
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedDuration = d['key']!),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF0F172A) : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Text(
                    d['label']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSlotSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '3. Hour Slots Management Panel',
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
        ),
        8.verticalSpace,
        SizedBox(
          height: 180.h,
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 3.2,
            crossAxisSpacing: 6.w,
            mainAxisSpacing: 6.h,
            physics: const NeverScrollableScrollPhysics(),
            children: _slotsConfig.map((item) {
              final isSelected = _selectedSlot == item['value'];
              final isBooked = item['status'] == 'Booked';
              final isBlocked = item['status'] == 'Blocked';
              final canSelect = !isBooked && !isBlocked;

              return GestureDetector(
                onTap: canSelect ? () => setState(() => _selectedSlot = item['value']!) : null,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFEEF2FF) :
                        (isBooked || isBlocked) ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF818CF8) :
                          (isBooked || isBlocked) ? const Color(0xFFE2E8F0) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item['label']!,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? const Color(0xFF4F46E5) :
                                (isBooked || isBlocked) ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isBooked ? const Color(0xFFF43F5E) :
                              isBlocked ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceSummary() {
    return Container(
      padding: EdgeInsets.all(Responsive.padding(context).w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Responsive.isMobile(context) ? 16.r : 24.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Property Manager & Ownership',
            style: TextStyle(
              fontSize: 9.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF64748B),
              letterSpacing: 1.5,
            ),
          ),
          12.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rate base option (${_selectedDuration.toUpperCase()})',
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B)),
              ),
              Text(
                '$_currencySymbol${_formatPrice(_rawSubtotal)}',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          if (_discountAmount > 0) ...[
            8.verticalSpace,
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Free Plan (0% Discount)',
                    style: TextStyle(fontSize: 11.sp, color: const Color(0xFF047857)),
                  ),
                  Text(
                    '-$_currencySymbol${_formatPrice(_discountAmount)}',
                    style: TextStyle(fontSize: 11.sp, color: const Color(0xFF047857)),
                  ),
                ],
              ),
            ),
          ],
          8.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Standard GST / taxes (18% calculated)',
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B)),
              ),
              Text(
                '$_currencySymbol${_formatPrice(_taxes)}',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          8.verticalSpace,
          Divider(color: const Color(0xFFF1F5F9)),
          4.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Net Cost',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
              ),
              Text(
                '$_currencySymbol${_formatPrice(_totalAmount)}',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFF4F46E5)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    if (_isUSD) {
      if (price >= 1000000) return '${(price / 1000000).toStringAsFixed(1)}M';
      return price.toInt().toString();
    }
    if (price >= 10000000) return '${(price / 10000000).toStringAsFixed(2)} Crore';
    if (price >= 100000) return '${(price / 100000).toStringAsFixed(2)} Lakh';
    return price.toInt().toString();
  }
}

class BookingConfig {
  final String duration;
  final String date;
  final String timeSlot;
  final double subtotal;
  final double taxes;
  final double totalAmount;

  const BookingConfig({
    required this.duration,
    required this.date,
    required this.timeSlot,
    required this.subtotal,
    required this.taxes,
    required this.totalAmount,
  });
}

class _BookingSummaryModal extends StatefulWidget {
  final Property property;
  final BookingConfig bookingConfig;
  final void Function(String method) onPaymentSuccess;

  const _BookingSummaryModal({
    required this.property,
    required this.bookingConfig,
    required this.onPaymentSuccess,
  });

  @override
  State<_BookingSummaryModal> createState() => _BookingSummaryModalState();
}

class _BookingSummaryModalState extends State<_BookingSummaryModal> {
  String _selectedMethod = 'UPI';
  String _cardNumber = '';
  String _cardHolder = '';
  String _cardExpiry = '';
  String _cardCvv = '';
  String _cardError = '';
  String _selectedBank = 'HDFC Bank';
  bool _paymentSuccess = false;

  final List<String> _banks = [
    'HDFC Bank', 'ICICI Bank', 'State Bank of India',
    'Axis Bank', 'Kotak Mahindra', 'Yes Bank',
  ];

  void _handleCardSubmit() {
    if (_cardNumber.length < 16) {
      setState(() => _cardError = 'Please enter a valid 16-digit card number.');
      return;
    }
    if (!_cardExpiry.contains('/')) {
      setState(() => _cardError = 'Expiry must be in MM/YY format.');
      return;
    }
    if (_cardCvv.length < 3) {
      setState(() => _cardError = 'Invalid security CVV code.');
      return;
    }
    setState(() => _cardError = '');
    widget.onPaymentSuccess(_selectedMethod);
  }

  @override
  Widget build(BuildContext context) {
    final isUSD = widget.property.country == 'USA';
    final currency = isUSD ? '\$' : '₹';
    final bc = widget.bookingConfig;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 700;
          return SingleChildScrollView(
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildSummaryPane(currency, bc),
                      ),
                      Container(width: 1.w, color: const Color(0xFFE2E8F0)),
                      Expanded(
                        flex: 6,
                        child: _buildPaymentPane(currency),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryPane(currency, bc),
                      Container(height: 1.w, color: const Color(0xFFE2E8F0)),
                      _buildPaymentPane(currency),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryPane(String currency, BookingConfig bc) {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step 9: Booking Summary',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.close, size: 18.w, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
          16.verticalSpace,
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  widget.property.image,
                  width: 56.w,
                  height: 56.w,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 56.w, height: 56.w,
                    color: const Color(0xFFF1F5F9),
                  ),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.property.name,
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.property.address,
                      style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          16.verticalSpace,
          Divider(color: const Color(0xFFE2E8F0)),
          8.verticalSpace,
          _buildSummaryRow('Reservation Date', bc.date),
          _buildSummaryRow('Chosen Duration', bc.duration),
          _buildSummaryRow('Time / Period', bc.timeSlot),
          8.verticalSpace,
          Divider(color: const Color(0xFFE2E8F0)),
          8.verticalSpace,
          _buildSummaryRow('Space Subtotal', '$currency${_f(bc.subtotal)}'),
          _buildSummaryRow('Integrated GST (18%)', '$currency${_f(bc.taxes)}'),
          4.verticalSpace,
          Divider(color: const Color(0xFFE2E8F0), thickness: 1.5),
          4.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Payable Amount',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
              ),
              Text(
                '$currency${_f(bc.totalAmount)}',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFF4F46E5)),
              ),
            ],
          ),
          16.verticalSpace,
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 14.w, color: const Color(0xFF6366F1)),
              8.horizontalSpace,
              Text(
                'Secure ISO 27001 Gateway',
                style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentPane(String currency) {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Step 10: Select Secure Payment Method',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF94A3B8),
              letterSpacing: 0.5,
            ),
          ),
          16.verticalSpace,
          Row(
            children: [
              _buildPaymentMethodTab('UPI', Icons.qr_code_2),
              8.horizontalSpace,
              _buildPaymentMethodTab('Credit Card', Icons.credit_card),
              8.horizontalSpace,
              _buildPaymentMethodTab('Debit Card', Icons.credit_card),
              8.horizontalSpace,
              _buildPaymentMethodTab('Net Banking', Icons.account_balance),
            ],
          ),
          16.verticalSpace,
          if (_selectedMethod == 'UPI') _buildUpiContent(currency),
          if (_selectedMethod == 'Credit Card' || _selectedMethod == 'Debit Card')
            _buildCardContent(currency, widget.bookingConfig.totalAmount),
          if (_selectedMethod == 'Net Banking') _buildNetBankingContent(),
          16.verticalSpace,
          Text(
            'By scheduling, you agree to our corporate lease terms.',
            style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTab(String label, IconData icon) {
    final isSelected = _selectedMethod == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMethod = label;
            _cardError = '';
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEEF2FF) : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16.w, color: isSelected ? const Color(0xFF6366F1) : const Color(0xFF94A3B8)),
              4.verticalSpace,
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFF64748B),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpiContent(String currency) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0), style: BorderStyle.solid),
          ),
          child: Column(
            children: [
              Text(
                'Scan BHIM UPI QR Code',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
              ),
              12.verticalSpace,
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(Icons.qr_code, size: 100.w, color: const Color(0xFF1E293B)),
              ),
              12.verticalSpace,
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Official VPA ID: ',
                      style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B)),
                    ),
                    TextSpan(
                      text: 'cospace@okhdfc',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        16.verticalSpace,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => widget.onPaymentSuccess('UPI'),
            icon: Icon(Icons.check, size: 14.w),
            label: Text(
              'Confirm & Simulate BHIM UPI Payment',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
          ),
        ),
        8.verticalSpace,
        Text(
          'Clicking above mimics receiving instant call-back validation check.',
          style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildCardContent(String currency, double total) {
    return Form(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                _buildCardField('Holder Name', 'E.g. Kunal Shah', (v) => _cardHolder = v),
                12.verticalSpace,
                _buildCardField('16-Digit Card Number', '4321 8820 9921 1002', (v) {
                  _cardNumber = v.replaceAll(RegExp(r'\D'), '');
                }, maxLength: 16, isNumber: true),
                12.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: _buildCardField('Expiry Date', 'MM/YY', (v) => _cardExpiry = v, maxLength: 5),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: _buildCardField('CVV PIN', '***', (v) {
                        _cardCvv = v.replaceAll(RegExp(r'\D'), '');
                      }, maxLength: 3, obscure: true, isNumber: true),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_cardError.isNotEmpty) ...[
            8.verticalSpace,
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, size: 14.w, color: const Color(0xFFE11D48)),
                  8.horizontalSpace,
                  Expanded(
                    child: Text(
                      _cardError,
                      style: TextStyle(fontSize: 11.sp, color: const Color(0xFFE11D48)),
                    ),
                  ),
                ],
              ),
            ),
          ],
          16.verticalSpace,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _handleCardSubmit,
              icon: Icon(Icons.check, size: 14.w),
              label: Text(
                'Secure Pay $currency${_f(total)}',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardField(String label, String hint, ValueChanged<String> onChanged, {int? maxLength, bool isNumber = false, bool obscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF64748B), letterSpacing: 0.5),
        ),
        4.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            onChanged: onChanged,
            obscureText: obscure,
            maxLength: maxLength,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              isDense: true,
              counterText: '',
            ),
            style: TextStyle(fontSize: 11.sp, fontFamily: isNumber ? 'monospace' : null),
          ),
        ),
      ],
    );
  }

  Widget _buildNetBankingContent() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose Authorized institution',
                style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF64748B), letterSpacing: 0.5),
              ),
              8.verticalSpace,
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: _banks.map((bank) {
                  final isSelected = _selectedBank == bank;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedBank = bank),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFEEF2FF) : Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        bank,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? const Color(0xFF4338CA) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        16.verticalSpace,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => widget.onPaymentSuccess('Net Banking'),
            icon: Icon(Icons.check, size: 14.w),
            label: Text(
              'Redirect to $_selectedBank Portal',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
          Text(
            value,
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }

  String _f(double v) => v.toInt().toString();
}

class _BookingConfirmationScreen extends StatelessWidget {
  final Booking booking;
  final Property property;

  const _BookingConfirmationScreen({
    required this.booking,
    required this.property,
  });

  @override
  Widget build(BuildContext context) {
    final isUSD = property.country == 'USA';
    final currency = isUSD ? '\$' : '₹';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: const Color(0xFF1E293B)),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Responsive.padding(context).w),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(Responsive.padding(context).w),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFFD1FAE5)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check_circle, color: Colors.white, size: 32.w),
                    ),
                    12.verticalSpace,
                    Text(
                      'Step 11: Booking confirmed successfully!',
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: const Color(0xFF064E3B)),
                    ),
                    8.verticalSpace,
                    Text(
                      'Your lease contract has been generated. Property owner ${property.ownerName} has been updated.',
                      style: TextStyle(fontSize: 12.sp, color: const Color(0xFF047857)),
                      textAlign: TextAlign.center,
                    ),
                    8.verticalSpace,
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Text(
                        'Booking ID: ${booking.id}',
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              _buildInvoiceReceipt(context, currency),
              16.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.print, size: 14.w),
                    label: Text('Print/Download Invoice PDF', style: TextStyle(fontSize: 11.sp)),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      side: BorderSide(color: const Color(0xFFE2E8F0)),
                    ),
                  ),
                  8.horizontalSpace,
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    icon: Icon(Icons.arrow_forward, size: 14.w),
                    label: Text('View My Bookings panel', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceReceipt(BuildContext context, String currency) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TAX INVOICE & RECEIPT',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF818CF8),
                        letterSpacing: 1,
                      ),
                    ),
                    4.verticalSpace,
                    Text(
                      'Commercial CoSpace Network',
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      'GST Registration: GSTIN-27AAACC4109D1ZP',
                      style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'BOOKING DATE',
                      style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8)),
                    ),
                    Text(
                      booking.bookingDate,
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(Responsive.padding(context).w),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BILLED TO (TENANT)',
                            style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 0.5),
                          ),
                          4.verticalSpace,
                          Text(booking.userName, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                          Text(booking.userPhone, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
                          Text(booking.userEmail, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROPERTY CHANNEL PARTNER',
                            style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 0.5),
                          ),
                          4.verticalSpace,
                          Text(property.ownerName, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                          Text(property.ownerPhone, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
                          Text('${property.address}, ${property.city}', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.network(
                          property.image,
                          width: 64.w,
                          height: 64.w,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 64.w, height: 64.w,
                            color: const Color(0xFFF1F5F9),
                          ),
                        ),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(property.name, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                            4.verticalSpace,
                            Wrap(
                              spacing: 16.w,
                              runSpacing: 4.h,
                              children: [
                                _buildInfoChip(Icons.calendar_today, 'Date: ${booking.date}'),
                                _buildInfoChip(Icons.access_time, 'Time: ${booking.timeSlot}'),
                                Text(
                                  'Model: ${booking.duration}',
                                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF4F46E5)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 500;
                    return isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildQrSection(),
                              const Spacer(),
                              SizedBox(
                                width: 200.w,
                                child: _buildLedgerSection(currency),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildQrSection(),
                              12.verticalSpace,
                              _buildLedgerSection(currency),
                            ],
                          );
                  },
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16.r)),
              border: Border(top: BorderSide(color: const Color(0xFFF1F5F9))),
            ),
            child: Center(
              child: Text(
                '© Commercial CoSpace Portal • Generated securely via automatic ledger.',
                style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrSection() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0), style: BorderStyle.solid),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Icon(Icons.qr_code, size: 72.w, color: const Color(0xFF1E293B)),
          ),
          12.horizontalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'QR Code Receipt',
                style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 0.5),
              ),
              4.verticalSpace,
              Text(
                'Present this scanned QR Code\nat workspace reception desk.',
                style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B)),
              ),
              4.verticalSpace,
              Text(
                booking.qrCodeValue,
                style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF4F46E5)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerSection(String currency) {
    return Column(
      children: [
        _buildLedgerRow('Lease Subtotal', '$currency${_f(booking.subtotal)}'),
        _buildLedgerRow('GST (18% Integrated)', '$currency${_f(booking.taxes)}'),
        _buildLedgerRow('Processing fee', 'FREE'),
        Divider(color: const Color(0xFFF1F5F9)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Amount Paid', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            Text(
              '$currency${_f(booking.totalAmount)}',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: const Color(0xFF4F46E5)),
            ),
          ],
        ),
        4.verticalSpace,
        Text(
          '● Transaction Status: PAID (${booking.paymentMethod.name})',
          style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF059669)),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11.w, color: const Color(0xFF94A3B8)),
        4.horizontalSpace,
        Text(text, style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildLedgerRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
          Text(value, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: value == 'FREE' ? const Color(0xFF059669) : const Color(0xFF1E293B))),
        ],
      ),
    );
  }

  String _f(double v) => v.toInt().toString();
}
