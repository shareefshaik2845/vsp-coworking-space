import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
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

  double get _discountAmount => 0;
  double get _subtotal => _rawSubtotal - _discountAmount;
  double get _taxes => (_subtotal * 0.18).roundToDouble();
  double get _totalAmount => _subtotal + _taxes;

  bool get _isUSD => widget.property.country == 'USA';
  String get _currencySymbol => _isUSD ? '\$' : '₹';

  void _handleProceedBooking() => _showPaymentModal(context);

  void _handleInquirySubmit() {
    setState(() => _submittingInquiry = true);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() { _submittingInquiry = false; _inquirySuccess = true; });
    });
  }

  void _showPaymentModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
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
              builder: (_) => _BookingConfirmationScreen(booking: booking, property: widget.property),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageGallery(images),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleSection(property),
                    16.verticalSpace,
                    _buildDescriptionSection(property),
                    16.verticalSpace,
                    _buildAmenitiesSection(property),
                    16.verticalSpace,
                    _buildOwnerSection(property),
                    16.verticalSpace,
                    if (_isBuyProperty) _buildInquiryForm(property) else _buildBookingForm(property),
                    80.verticalSpace,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageGallery(List<String> images) {
    return Column(
      children: [
        ClipRRect(
          child: SizedBox(
            height: 280.h,
            width: double.infinity,
            child: Stack(
              children: [
                Image.network(
                  images[_activeImageIndex],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.divider,
                    child: Icon(Icons.image, size: 48.w, color: AppColors.textHint),
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black38],
                    ),
                  ),
                ),
                Positioned(
                  top: 16.h,
                  left: 16.w,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(CupertinoIcons.back, size: 18.w, color: AppColors.textPrimary),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 16.h,
                  left: 16.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.image_outlined, size: 14.w, color: Colors.white),
                        SizedBox(width: 6.w),
                        Text(
                          '${_activeImageIndex + 1} / ${images.length}',
                          style: TextStyle(fontSize: 12.sp, color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (images.length > 1)
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: SizedBox(
              height: 56.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: images.length,
                separatorBuilder: (_, __) => 8.horizontalSpace,
                itemBuilder: (context, index) {
                  final isActive = index == _activeImageIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _activeImageIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 72.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: isActive ? AppColors.primary : AppColors.border,
                          width: isActive ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9.r),
                        child: Image.network(
                          images[index],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) => Container(color: AppColors.divider),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTitleSection(Property property) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildTag(property.category.value.replaceAll('_', ' '), AppColors.primary.withValues(alpha: 0.1), AppColors.primary),
            SizedBox(width: 8.w),
            _buildTag(property.subtype, AppColors.divider, AppColors.textSecondary),
          ],
        ),
        12.verticalSpace,
        Text(property.name, style: AppTextStyles.h2),
        8.verticalSpace,
        Row(
          children: [
            Icon(Icons.location_on_outlined, size: 16.w, color: AppColors.textSecondary),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                '${property.address}, ${property.area.isNotEmpty ? '${property.area}, ' : ''}${property.city}, ${property.state}',
                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
        8.verticalSpace,
        Row(
          children: [
            Icon(Icons.star_rounded, size: 18.w, color: AppColors.warning),
            SizedBox(width: 4.w),
            Text(property.rating.toString(), style: AppTextStyles.subtitle),
            SizedBox(width: 4.w),
            Text('(${property.reviewsCount} reviews)', style: AppTextStyles.caption),
            const Spacer(),
            Text(
              Formatters.formatPrice(property.price, property.country),
              style: AppTextStyles.price,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTag(String text, Color bg, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6.r)),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: textColor),
      ),
    );
  }

  Widget _buildDescriptionSection(Property property) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About this space', style: AppTextStyles.subtitle),
          8.verticalSpace,
          Text(property.description, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildAmenitiesSection(Property property) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Amenities', style: AppTextStyles.subtitle),
          12.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: property.amenities.map((amenity) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 14.w, color: AppColors.success),
                    SizedBox(width: 6.w),
                    Text(amenity, style: AppTextStyles.caption),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerSection(Property property) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hosted by', style: AppTextStyles.subtitle),
          12.verticalSpace,
          Row(
            children: [
              CircleAvatar(
                radius: 24.w,
                backgroundColor: AppColors.primary,
                child: Text(
                  property.ownerName.isNotEmpty ? property.ownerName[0].toUpperCase() : '?',
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(property.ownerName, style: AppTextStyles.bodyMedium),
                    Text(property.ownerEmail, style: AppTextStyles.caption.copyWith(color: AppColors.primary)),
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
                  icon: Icon(Icons.phone, size: 14.w),
                  label: Text('Call', style: AppTextStyles.bodyMedium),
                ),
              ),
              8.horizontalSpace,
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.email_outlined, size: 14.w),
                  label: Text('Email', style: AppTextStyles.bodyMedium),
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
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTag('Direct Sales', AppColors.success.withValues(alpha: 0.1), AppColors.success),
          8.verticalSpace,
          Text('Inquire & Schedule Visit', style: AppTextStyles.subtitle),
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
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submittingInquiry ? null : _handleInquirySubmit,
                child: _submittingInquiry
                    ? SizedBox(width: 16.w, height: 16.w, child: CircularProgressIndicator(strokeWidth: 2.w, color: Colors.white))
                    : Text('Submit Inquiry', style: AppTextStyles.button),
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
          width: 56.w, height: 56.w,
          decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(Icons.check, color: AppColors.success, size: 28.w),
        ),
        12.verticalSpace,
        Text('Inquiry Submitted', style: AppTextStyles.subtitle),
        8.verticalSpace,
        Text(
          'Our team will contact you shortly to arrange a site visit.',
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
        16.verticalSpace,
        TextButton(
          onPressed: () => setState(() { _inquirySuccess = false; _inquiryMessage = ''; }),
          child: Text('Submit Another', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Preferred Date', style: AppTextStyles.label),
        8.verticalSpace,
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 90)),
            );
            if (date != null) setState(() => _selectedDate = date.toIso8601String().split('T').first);
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 16.w, color: AppColors.textHint),
                SizedBox(width: 12.w),
                Text(_selectedDate, style: AppTextStyles.body),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInquiryTypeSelector() {
    final types = [
      {'key': 'site_visit', 'label': 'Site Visit'},
      {'key': 'pricing', 'label': 'Pricing'},
      {'key': 'negotiation', 'label': 'Negotiation'},
      {'key': 'general', 'label': 'General'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Inquiry Type', style: AppTextStyles.label),
        8.verticalSpace,
        Wrap(
          spacing: 8.w, runSpacing: 8.h,
          children: types.map((t) {
            final isSelected = _inquiryType == t['key'];
            return GestureDetector(
              onTap: () => setState(() => _inquiryType = t['key']!),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.background,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: isSelected ? Colors.transparent : AppColors.border),
                ),
                child: Text(
                  t['label']!,
                  style: AppTextStyles.small.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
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
        Text('Message', style: AppTextStyles.label),
        8.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            maxLines: 3,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Tell us about your requirements...',
              hintStyle: AppTextStyles.body.copyWith(color: AppColors.textHint),
              contentPadding: EdgeInsets.all(14.w),
            ),
            onChanged: (v) => _inquiryMessage = v,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingForm(Property property) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTag('Instant Booking', AppColors.primary.withValues(alpha: 0.1), AppColors.primary),
          8.verticalSpace,
          Text('Book this workspace', style: AppTextStyles.subtitle),
          16.verticalSpace,
          _buildCalendarSelector(),
          16.verticalSpace,
          _buildDurationSelector(),
          if (_selectedDuration == 'hourly') ...[16.verticalSpace, _buildSlotSelector()],
          16.verticalSpace,
          _buildInvoiceSummary(),
          16.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton.icon(
              onPressed: _handleProceedBooking,
              icon: Icon(Icons.arrow_forward, size: 16.w),
              label: Text('Proceed to Payment', style: AppTextStyles.button),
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
        Text('Select Date', style: AppTextStyles.label),
        8.verticalSpace,
        Row(
          children: _calendarDates.map((item) {
            final isSelected = _selectedDate == item['date'];
            final isBlocked = item['status'] == 'Blocked';
            return Expanded(
              child: GestureDetector(
                onTap: isBlocked ? null : () => setState(() => _selectedDate = item['date']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.background,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        item['label']!,
                        style: AppTextStyles.small.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        isBlocked ? 'Blocked' : 'Open',
                        style: TextStyle(
                          fontSize: 9.sp,
                          color: isSelected ? Colors.white70 : AppColors.textHint,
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
        Text('Duration', style: AppTextStyles.label),
        8.verticalSpace,
        Row(
          children: durations.map((d) {
            final isSelected = _selectedDuration == d['key'];
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedDuration = d['key']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.secondary : AppColors.background,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? AppColors.secondary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    d['label']!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.small.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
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
        Text('Available Slots', style: AppTextStyles.label),
        8.verticalSpace,
        SizedBox(
          height: 160.h,
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 3.5,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 8.h,
            physics: const NeverScrollableScrollPhysics(),
            children: _slotsConfig.map((item) {
              final isSelected = _selectedSlot == item['value'];
              final isBooked = item['status'] == 'Booked';
              final isBlocked = item['status'] == 'Blocked';
              final canSelect = !isBooked && !isBlocked;

              return GestureDetector(
                onTap: canSelect ? () => setState(() => _selectedSlot = item['value']!) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.background,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item['label']!,
                          style: AppTextStyles.small.copyWith(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        width: 6.w, height: 6.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isBooked ? AppColors.error : isBlocked ? AppColors.warning : AppColors.success,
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
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildInvoiceRow('Base rate (${_selectedDuration.toUpperCase()})', '$_currencySymbol${_formatPrice(_rawSubtotal)}'),
          if (_discountAmount > 0) ...[
            4.verticalSpace,
            _buildInvoiceRow('Discount', '-$_currencySymbol${_formatPrice(_discountAmount)}', valueColor: AppColors.success),
          ],
          4.verticalSpace,
          _buildInvoiceRow('GST (18%)', '$_currencySymbol${_formatPrice(_taxes)}'),
          8.verticalSpace,
          Divider(color: AppColors.border, thickness: 1),
          4.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppTextStyles.subtitle),
              Text('$_currencySymbol${_formatPrice(_totalAmount)}', style: AppTextStyles.priceSmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(value, style: AppTextStyles.bodyMedium.copyWith(color: valueColor)),
      ],
    );
  }

  String _formatPrice(double price) {
    if (_isUSD) {
      if (price >= 1000000) return '${(price / 1000000).toStringAsFixed(1)}M';
      return price.toInt().toString();
    }
    if (price >= 10000000) return '${(price / 10000000).toStringAsFixed(2)} Cr';
    if (price >= 100000) return '${(price / 100000).toStringAsFixed(2)} L';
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

  final List<Map<String, dynamic>> _paymentMethods = [
    {'key': 'UPI', 'label': 'UPI', 'icon': Icons.qr_code_scanner_rounded},
    {'key': 'Credit Card', 'label': 'Credit Card', 'icon': Icons.credit_card_rounded},
    {'key': 'Debit Card', 'label': 'Debit Card', 'icon': Icons.credit_card_outlined},
    {'key': 'Net Banking', 'label': 'Net Banking', 'icon': Icons.account_balance_rounded},
  ];

  void _handleCardSubmit() {
    if (_cardNumber.length < 16) {
      setState(() => _cardError = 'Enter a valid 16-digit card number.');
      return;
    }
    if (!_cardExpiry.contains('/')) {
      setState(() => _cardError = 'Expiry must be in MM/YY format.');
      return;
    }
    if (_cardCvv.length < 3) {
      setState(() => _cardError = 'Invalid CVV.');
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
      padding: EdgeInsets.all(20.w),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Complete Payment', style: AppTextStyles.subtitle),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, size: 20.w, color: AppColors.textHint),
                ),
              ],
            ),
            20.verticalSpace,
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.network(
                    widget.property.image,
                    width: 56.w, height: 56.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 56.w, height: 56.w,
                      color: AppColors.divider,
                    ),
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.property.name, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(widget.property.address, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Text('$currency${_f(bc.totalAmount)}', style: AppTextStyles.priceSmall),
              ],
            ),
            20.verticalSpace,
            Text('Payment Method', style: AppTextStyles.label),
            12.verticalSpace,
            Row(
              children: _paymentMethods.map((m) {
                final isSelected = _selectedMethod == m['key'];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedMethod = m['key'] as String),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.symmetric(horizontal: 3.w),
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.background,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(m['icon'] as IconData, size: 20.w, color: isSelected ? AppColors.primary : AppColors.textHint),
                          4.verticalSpace,
                          Text(
                            m['label'] as String,
                            style: AppTextStyles.small.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_selectedMethod == 'Credit Card' || _selectedMethod == 'Debit Card') ...[
              20.verticalSpace,
              _buildCardForm(),
            ],
            if (_selectedMethod == 'UPI') ...[
              20.verticalSpace,
              _buildUpiSection(),
            ],
            if (_selectedMethod == 'Net Banking') ...[
              20.verticalSpace,
              _buildNetBankingSection(),
            ],
            20.verticalSpace,
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: () => widget.onPaymentSuccess(_selectedMethod),
                child: Text('Pay $currency${_f(bc.totalAmount)}', style: AppTextStyles.button),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Card Number', style: AppTextStyles.label),
        6.verticalSpace,
        TextField(
          decoration: _paymentInputDec('1234 5678 9012 3456'),
          keyboardType: TextInputType.number,
          maxLength: 16,
          onChanged: (v) => _cardNumber = v,
        ),
        12.verticalSpace,
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Expiry', style: AppTextStyles.label),
                  6.verticalSpace,
                  TextField(
                    decoration: _paymentInputDec('MM/YY'),
                    onChanged: (v) => _cardExpiry = v,
                  ),
                ],
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CVV', style: AppTextStyles.label),
                  6.verticalSpace,
                  TextField(
                    decoration: _paymentInputDec('***'),
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    onChanged: (v) => _cardCvv = v,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_cardError.isNotEmpty) ...[
          8.verticalSpace,
          Text(_cardError, style: AppTextStyles.small.copyWith(color: AppColors.error)),
        ],
      ],
    );
  }

  Widget _buildUpiSection() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.qr_code_rounded, size: 32.w, color: AppColors.primary),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Scan to Pay', style: AppTextStyles.bodyMedium),
                Text('Use any UPI app to scan', style: AppTextStyles.caption),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 14.w, color: AppColors.textHint),
        ],
      ),
    );
  }

  Widget _buildNetBankingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Bank', style: AppTextStyles.label),
        8.verticalSpace,
        DropdownButtonFormField<String>(
          value: _selectedBank,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: AppColors.border),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          ),
          items: _banks.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
          onChanged: (v) => setState(() => _selectedBank = v!),
        ),
      ],
    );
  }

  InputDecoration _paymentInputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.background,
      counterText: '',
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  String _f(double v) => v.toInt().toString();
}



class _BookingConfirmationScreen extends StatelessWidget {
  final Booking booking;
  final Property property;

  const _BookingConfirmationScreen({required this.booking, required this.property});

  String get _currencySymbol => property.country == 'USA' ? '\$' : '₹';

  @override
  Widget build(BuildContext context) {
    final currency = _currencySymbol;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface.withValues(alpha: 0.8),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(Icons.arrow_back_rounded, size: 18.w, color: AppColors.textPrimary),
          ),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
        title: Text('Confirmation', style: AppTextStyles.h4),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            // Success banner
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.success.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 60.w, height: 60.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.success, AppColors.success.withValues(alpha: 0.8)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.success.withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(Icons.check_circle_rounded, size: 30.w, color: Colors.white),
                  ),
                  SizedBox(height: 14.h),
                  Text('Booking Confirmed!', style: AppTextStyles.h3),
                  SizedBox(height: 6.h),
                  Text(
                    'Your lease contract has been generated.',
                    style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long_rounded, size: 14.w, color: AppColors.success),
                        SizedBox(width: 6.w),
                        Text(
                          booking.id,
                          style: AppTextStyles.mono.copyWith(
                            fontWeight: FontWeight.w700, fontSize: 10.sp, color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Tax Invoice & Receipt card
            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Invoice header - gradient (matching nav indicator)
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.receipt_long_rounded,
                                        size: 16.w, color: Colors.white.withValues(alpha: 0.7)),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'TAX INVOICE & RECEIPT',
                                      style: AppTextStyles.mono.copyWith(
                                        color: Colors.white.withValues(alpha: 0.7),
                                        fontSize: 9.sp,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  'VSP CoSpace Network',
                                  style: AppTextStyles.h4.copyWith(
                                    color: Colors.white, fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    'GSTIN-27AAACC4109D1ZP',
                                    style: AppTextStyles.mono.copyWith(
                                      color: Colors.white.withValues(alpha: 0.6),
                                      fontSize: 8.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'BOOKING DATE',
                                  style: AppTextStyles.mono.copyWith(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 8.sp,
                                    letterSpacing: 1,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  booking.bookingDate,
                                  style: AppTextStyles.small.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 5.w, height: 5.w,
                                        decoration: BoxDecoration(
                                          color: AppColors.success,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        'PAID',
                                        style: AppTextStyles.mono.copyWith(
                                          color: AppColors.success,
                                          fontSize: 8.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Body
                  Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Billed To vs Property Channel Partner
                        Container(
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _detailColumn(
                                      'Billed To (Tenant)',
                                      [
                                        _detailRow(booking.userName, isName: true),
                                        _detailRow(booking.userPhone),
                                        _detailRow(booking.userEmail),
                                        _detailRow('Org: Business Workspace Partner', isSecondary: true),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: _detailColumn(
                                      'Property Channel Partner',
                                      [
                                        _detailRow('Operator: ${property.ownerName}', isName: true),
                                        _detailRow('Direct: ${property.ownerPhone}'),
                                        _detailRow('${property.address}, ${property.city}'),
                                      ],
                                    ),
                                  ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                        SizedBox(height: 16.h),

                        // Space Reserved
                        Text(
                          'SPACE RESERVED',
                          style: AppTextStyles.mono.copyWith(
                            color: AppColors.textTertiary,
                            fontSize: 9.sp,
                            letterSpacing: 1.5,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.r),
                                child: CachedNetworkImage(
                                  imageUrl: property.image,
                                  width: 60.w, height: 60.w,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Container(
                                    color: AppColors.divider,
                                    child: Icon(Icons.business, size: 24.w, color: AppColors.textHint),
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(property.name,
                                        style: AppTextStyles.bodyMedium.copyWith(
                                            fontWeight: FontWeight.w600)),
                                    SizedBox(height: 6.h),
                                    Wrap(
                                      spacing: 16.w,
                                      runSpacing: 6.h,
                                      children: [
                                        _descBadge(Icons.calendar_month_rounded, booking.date),
                                        _descBadge(Icons.access_time_rounded, booking.timeSlot),
                                        _descBadge(Icons.timer_outlined, booking.duration,
                                            color: AppColors.primary),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 16.h),

                        // QR Code + Financial Ledger
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // QR Code (narrow)
                              Expanded(
                                flex: 5,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14.r),
                                  child: Container(
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      border: Border.all(color: AppColors.border),
                                    ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 56.w, height: 56.w,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10.r),
                                          border: Border.all(color: AppColors.border),
                                        ),
                                        child: Center(
                                          child: Icon(Icons.qr_code_rounded,
                                              size: 40.w, color: AppColors.textPrimary),
                                        ),
                                      ),
                                      SizedBox(height: 6.h),
                                      Text(
                                        'QR Code',
                                        style: AppTextStyles.captionBold.copyWith(
                                          color: AppColors.textTertiary,
                                          fontSize: 8.sp,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        'Show at reception',
                                        style: AppTextStyles.small.copyWith(
                                            fontSize: 8.sp, color: AppColors.textSecondary),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        booking.qrCodeValue,
                                        style: AppTextStyles.mono.copyWith(
                                            fontSize: 7.sp, color: AppColors.primary),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            // Financial Ledger (wider)
                            Expanded(
                              flex: 7,
                              child: Container(
                                padding: EdgeInsets.all(14.w),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PAYMENT SUMMARY',
                                      style: AppTextStyles.mono.copyWith(
                                        color: AppColors.textTertiary,
                                        fontSize: 8.sp,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    SizedBox(height: 10.h),
                                    _ledgerRow('Subtotal', '$currency${booking.subtotal.toInt()}'),
                                    SizedBox(height: 6.h),
                                    _ledgerRow('GST (18%)', '$currency${booking.taxes.toInt()}'),
                                    SizedBox(height: 6.h),
                                    _ledgerRow('Processing', 'FREE',
                                        valueColor: AppColors.success),
                                    Divider(height: 14, color: AppColors.divider),
                                    _ledgerRow(
                                      'Total Paid',
                                      '$currency${booking.totalAmount.toInt()}',
                                      isBold: true,
                                      valueSize: 16,
                                      valueColor: AppColors.primary,
                                    ),
                                    SizedBox(height: 6.h),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8.w, vertical: 4.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: Text(
                                        'PAID via ${booking.paymentMethod.name.toUpperCase()}',
                                        style: AppTextStyles.mono.copyWith(
                                            color: AppColors.success,
                                            fontSize: 7.sp,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ],
                    ),
                  ),

                  // Footer
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified_rounded,
                            size: 12.w, color: AppColors.textTertiary),
                        SizedBox(width: 6.w),
                        Text(
                          'VSP CoSpace Portal  •  Auto-generated ledger receipt',
                          style: AppTextStyles.small.copyWith(
                            fontSize: 9.sp, color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              Icon(Icons.check_circle_rounded, size: 16.w, color: Colors.white),
                              SizedBox(width: 8.w),
                              Text('Invoice PDF downloaded: ${booking.id}',
                                  style: AppTextStyles.small.copyWith(color: Colors.white)),
                            ],
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r)),
                          backgroundColor: AppColors.textPrimary,
                        ),
                      );
                    },
                    icon: Icon(Icons.download_rounded, size: 18.w),
                    label: Text('Download',
                        style: AppTextStyles.buttonSmall.copyWith(color: AppColors.textSecondary)),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r)),
                      side: BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).popUntil((route) => route.isFirst),
                    icon: Icon(Icons.arrow_forward_rounded, size: 18.w),
                    label: Text('View My Bookings',
                        style: AppTextStyles.buttonSmall),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r)),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _detailColumn(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.mono.copyWith(
            color: AppColors.textTertiary,
            fontSize: 8.sp,
            letterSpacing: 1,
          ),
        ),
        SizedBox(height: 8.h),
        ...rows,
      ],
    );
  }

  Widget _detailRow(String text, {bool isName = false, bool isSecondary = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Text(
        text,
        style: isName
            ? AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)
            : isSecondary
                ? AppTextStyles.small.copyWith(fontSize: 9.sp, color: AppColors.textTertiary)
                : AppTextStyles.small,
      ),
    );
  }

  Widget _descBadge(IconData icon, String text, {Color? color}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.w, color: color ?? AppColors.textTertiary),
          SizedBox(width: 4.w),
          Text(text,
              style: AppTextStyles.small.copyWith(
                fontSize: 8.sp, color: color ?? AppColors.textSecondary,
              )),
        ],
      ),
    );
  }

  Widget _ledgerRow(String label, String value,
      {bool isBold = false, double valueSize = 11.0, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppTextStyles.small.copyWith(
                fontSize: 10.sp,
                color: AppColors.textTertiary,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
        Text(value,
            style: AppTextStyles.small.copyWith(
                fontSize: valueSize.sp,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary)),
      ],
    );
  }
}

