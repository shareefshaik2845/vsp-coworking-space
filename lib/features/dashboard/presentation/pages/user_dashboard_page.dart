import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/domain/entities/user_profile.dart';
import '../../../catalog/domain/entities/property.dart';
import '../../../catalog/domain/entities/property_category.dart';
import '../../../catalog/presentation/bloc/catalog_bloc.dart';
import '../../../booking/domain/entities/booking.dart';
import '../../../property_details/presentation/pages/property_details_page.dart';
import '../../../booking/presentation/bloc/booking_bloc.dart';
import '../../../booking/presentation/widgets/reschedule_bottom_sheet.dart';
import '../../../booking/presentation/widgets/cancel_booking_dialog.dart';

class Inquiry {
  final String id;
  final String propertyId;
  final String userName;
  final String userPhone;
  final String category;
  final String message;
  final String preferredDate;
  const Inquiry({
    required this.id, required this.propertyId, required this.userName,
    required this.userPhone, required this.category, required this.message,
    required this.preferredDate,
  });
}

enum _BillingCycle { monthly, yearly }
enum _CheckoutPaymentMethod { upi, creditCard, netBanking }

final _initialProperties = [
  Property(
    id: 'user-prop-1', name: 'VSP Cyber Heights Workspace',
    address: 'Plot 42, HITEC City', country: 'India', state: 'Telangana',
    city: 'Hyderabad', area: 'Gachibowli', category: PropertyCategory.coworking,
    subtype: 'Hot Desk', price: 350, seatingCapacity: 10,
    image: 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=400&h=200&q=80',
    images: [], description: 'Premium coworking space in HITEC City',
    amenities: ['WiFi', 'Parking', 'AC'], isVerified: true,
    ownerName: 'Kunal Shah', ownerEmail: 'kunal@credstory.com',
    ownerPhone: '+91 99887 76655', ownerId: 'usr-1', createdAt: '2025-05-10',
    rating: 4.5, reviewsCount: 12,
  ),
  Property(
    id: 'user-prop-2', name: 'Prime Orchid Apartments',
    address: 'Banjara Hills', country: 'India', state: 'Telangana',
    city: 'Hyderabad', area: 'Banjara Hills', category: PropertyCategory.coworking,
    subtype: 'Private Cabin', price: 8500000, seatingCapacity: null,
    image: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=400&h=200&q=80',
    images: [], description: 'Premium residential apartment', amenities: ['Security', 'Parking', 'Power Backup'],
    isVerified: false, ownerName: 'Kunal Shah', ownerEmail: 'kunal@credstory.com',
    ownerPhone: '+91 99887 76655', ownerId: 'usr-1', createdAt: '2025-06-01',
    rating: 4.0, reviewsCount: 3,
  ),
];

final _initialBookings = [
  Booking(
    id: 'VSP-BOOK-48291', propertyId: 'prop-1',
    propertyName: 'Innov8 Coworking HITEC City', propertyImage: '',
    propertyAddress: 'HITEC City, Hyderabad', userId: 'usr-1',
    userName: 'Kunal Shah', userPhone: '+91 99887 76655',
    userEmail: 'kunal@credstory.com', date: 'Jun 15, 2025',
    timeSlot: '09:00 AM - 01:00 PM', duration: 'Half Day',
    totalAmount: 7080, status: BookingStatus.accepted,
    paymentMethod: PaymentMethod.upi, paymentStatus: PaymentStatus.paid,
    bookingDate: 'Jun 10, 2025', qrCodeValue: 'QR-VSP-48291',
    subtotal: 6000, taxes: 1080,
  ),
  Booking(
    id: 'VSP-BOOK-71562', propertyId: 'prop-2',
    propertyName: '91Springboard Koramangala', propertyImage: '',
    propertyAddress: 'Koramangala, Bengaluru', userId: 'usr-1',
    userName: 'Kunal Shah', userPhone: '+91 99887 76655',
    userEmail: 'kunal@credstory.com', date: 'Jun 20, 2025',
    timeSlot: 'Full Day', duration: 'Full Day',
    totalAmount: 236, status: BookingStatus.pending,
    paymentMethod: PaymentMethod.upi, paymentStatus: PaymentStatus.pending,
    bookingDate: 'Jun 12, 2025', qrCodeValue: 'QR-VSP-71562',
    subtotal: 200, taxes: 36,
  ),
];



final _amenitiesList = [
  'WiFi', 'Parking', 'Security', 'Power Backup', 'Reception',
  'Cafeteria', 'Pantry', 'Lift', 'Air Conditioning', 'Conference Rooms',
  'Visitor Management',
];

class UserDashboardPage extends StatefulWidget {
  final String initialTab;
  const UserDashboardPage({super.key, this.initialTab = 'bookings'});

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  late String _activeTab;
  final List<Inquiry> _inquiries = [
    Inquiry(id: 'inq-1', propertyId: 'user-prop-1', userName: 'Rahul Verma', userPhone: '+91 98765 43210', category: 'Corporate Lease', message: 'Interested in a 6-month lease for 10 desks.', preferredDate: '2025-07-01'),
    Inquiry(id: 'inq-2', propertyId: 'user-prop-1', userName: 'Priya Kapoor', userPhone: '+91 99887 76655', category: 'Hot Desk', message: 'Need 2 hot desks for 3 months.', preferredDate: '2025-06-20'),
  ];

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    context.read<CatalogBloc>().add(const CatalogLoad(userId: 'user1'));
  }

  // Invoice
  Booking? _invoiceBooking;

  // Subscription
  _BillingCycle _billingCycle = _BillingCycle.monthly;
  String? _checkoutPlan;
  _CheckoutPaymentMethod _checkoutPayment = _CheckoutPaymentMethod.upi;
  String _paymentCardNumber = '';
  String _paymentUpiId = '';
  bool _submittingUpgrade = false;
  String _upgradeMessage = '';

  // Add Property form
  String _formTitle = '';
  String _formAddress = '';
  String _formCountry = 'India';
  String _formState = 'Hyderabad';
  String _formCity = 'Hyderabad';
  String _formArea = 'Gachibowli';
  String _formCategory = 'coworking';
  String _formSubtype = 'Hot Desk';
  double _formPrice = 500;
  int _formCapacity = 10;
  String _formDescription = '';
  List<String> _formAmenities = ['WiFi', 'Air Conditioning'];
  String _formImage = 'https://images.unsplash.com/photo-1497215728101-856f4ea42174?auto=format&fit=crop&w=800&q=80';
  bool _formDocUploaded = false;
  bool _formMediaUploaded = false;
  bool _formSubmitted = false;

  int _verifiedCount(List<Property> properties) => properties.where((p) => p.isVerified).length;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final bookingState = context.watch<BookingBloc>().state;
    final myBookings = bookingState.bookings;
    final myProperties = context.watch<CatalogBloc>().state.properties.where((p) => p.ownerId == user?.id).toList();
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.all(Responsive.padding(context).w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMetricsRow(myBookings, myProperties),
              AppSpacing.lg.verticalSpace,
              _buildMainCard(user, myBookings, myProperties),
            ],
          ),
        ),
        if (_invoiceBooking != null) _buildInvoiceModal(),
      ],
    );
  }

  Widget _buildMetricsRow(List<Booking> myBookings, List<Property> myProperties) {
    final activeBookingsCount = myBookings.where((b) => b.status == BookingStatus.accepted || b.status == BookingStatus.pending).length;
    final totalInvestmentSum = myBookings.where((b) => b.paymentStatus == PaymentStatus.paid && b.status != BookingStatus.cancelled)
        .fold(0.0, (s, b) => s + b.totalAmount);
    final metrics = [
      ('🔑', 'Active Bookings', '$activeBookingsCount spots', const Color(0xFFEEF2FF)),
      ('🏡', 'Invested Capital', '₹${totalInvestmentSum.toInt()}', const Color(0xFFECFDF5)), // symbol dynamic per booking, simplified to ₹
      ('🏢', 'My Listings', '${myProperties.length} listed', const Color(0xFFFFFBEB)),
      ('🛡️', 'Verified Assets', '${_verifiedCount(myProperties)} / ${myProperties.length}', const Color(0xFFEEF2FF)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 500;
        return Wrap(
          spacing: Responsive.wrapSpacing(context).w,
          runSpacing: Responsive.wrapRunSpacing(context).h,
          children: metrics.map((m) => _MetricCard(
            emoji: m.$1, label: m.$2, value: m.$3, bgColor: m.$4,
            width: isWide ? null : double.infinity,
          )).toList(),
        );
      },
    );
  }

  Widget _buildMainCard(UserProfile? user, List<Booking> myBookings, List<Property> myProperties) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          _buildTabBar(user),
          Padding(
            padding: EdgeInsets.all(Responsive.padding(context).w),
            child: _buildTabContent(myBookings, myProperties),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(UserProfile? user) {
    final tabs = [
      ('bookings', 'Workspace Bookings', Icons.calendar_month_outlined),
      ('listings', 'My Properties', Icons.business_outlined),
      ('add_property', 'Sell/Rent Out Property', Icons.add_circle_outline),
      ('favorites', 'Saved Favorites', Icons.favorite_outline),
      ('transactions', 'Transaction Log', Icons.credit_card_outlined),
      ('subscriptions', 'Subscription Plans', Icons.workspace_premium_outlined),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.responsivePadding(context).w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(right: 12.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...tabs.map((t) {
                    final isSelected = _activeTab == t.$1;
                    return GestureDetector(
                      onTap: () => setState(() => _activeTab = t.$1),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        margin: EdgeInsets.only(right: 6.w),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(t.$3, size: 13.w, color: isSelected ? Colors.white : const Color(0xFF475569)),
                            6.horizontalSpace,
                            Text(
                              t.$2,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : const Color(0xFF475569),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  SizedBox(width: 8.w),
                ],
              ),
            ),
          ),
          if (user != null)
            Flexible(
              child: Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: Text(
                  'Logged: ${user.email}',
                  style: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8), fontFamily: 'monospace'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabContent(List<Booking> myBookings, List<Property> myProperties) {
    switch (_activeTab) {
      case 'bookings': return _buildBookingsTab(myBookings);
      case 'listings': return _buildListingsTab(myProperties);
      case 'add_property': return _buildAddPropertyTab();
      case 'favorites': return _buildFavoritesTab();
      case 'transactions': return _buildTransactionsTab(myBookings);
      case 'subscriptions': return _buildSubscriptionsTab();
      default: return const SizedBox();
    }
  }

  // ──── 1. BOOKINGS TAB ────
  Widget _buildBookingsTab(List<Booking> myBookings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Active Desks & Private Cabin Reservations',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Text('Total processed logs: ${myBookings.length}',
                  style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        16.verticalSpace,
        if (myBookings.isEmpty)
          _buildEmptyState('🗓️', 'No Active Space Reservations',
              'You haven\'t reserved any coworking desks, cabins, or conference halls yet.')
        else
          Wrap(
            spacing: 16.w,
            runSpacing: 16.h,
            children: myBookings.map((b) => _buildBookingCard(b)).toList(),
          ),
      ],
    );
  }

  Widget _buildBookingCard(Booking b) {
    final statusColor = b.status == BookingStatus.accepted
        ? const Color(0xFF047857)
        : b.status == BookingStatus.pending
            ? const Color(0xFFB45309)
            : const Color(0xFFBE123C);
    final statusBg = b.status == BookingStatus.accepted
        ? const Color(0xFFECFDF5)
        : b.status == BookingStatus.pending
            ? const Color(0xFFFFFBEB)
            : const Color(0xFFFFF1F2);

    return Container(
      width: Responsive.cardWidth(context),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(b.id, style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'monospace'), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    8.horizontalSpace,
                    Flexible(
                      child: Text('Booked on ${b.bookingDate.split(' ')[0]}',
                          style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(4.r)),
                child: Text(
                  b.status.name.toUpperCase(),
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ),
            ],
          ),
          8.verticalSpace,
          Text(b.propertyName, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)), maxLines: 1, overflow: TextOverflow.ellipsis),
          4.verticalSpace,
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 11.w, color: const Color(0xFF94A3B8)),
              4.horizontalSpace,
              Expanded(child: Text(b.propertyAddress, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          12.verticalSpace,
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_month, size: 12.w, color: AppColors.primary),
                8.horizontalSpace,
                Text(b.date, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF475569))),
                const Spacer(),
                Icon(Icons.access_time_rounded, size: 12.w, color: AppColors.primary),
                8.horizontalSpace,
                Text(b.timeSlot, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF475569))),
              ],
            ),
          ),
          12.verticalSpace,
          Container(
            padding: EdgeInsets.only(top: 12.h),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF1F5F9)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Paid', style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF64748B), letterSpacing: 1)),
                    Text('${b.paymentMethod == PaymentMethod.creditCard ? '\$' : '₹'}${b.totalAmount.toInt()}', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'monospace')),
                  ],
                ),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.description_outlined, size: 16.w, color: const Color(0xFF64748B)),
                      onPressed: () => setState(() => _invoiceBooking = b),
                      padding: EdgeInsets.all(6.w),
                      constraints: BoxConstraints(minWidth: 28.w, minHeight: 28.w),
                      tooltip: 'Generate Invoice Receipt',
                    ),
                    if (b.status != BookingStatus.cancelled && b.status != BookingStatus.rejected) ...[
                      SizedBox(
                        height: 28.h,
                        child: ElevatedButton(
                          onPressed: () => RescheduleBottomSheet.show(context, b),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEEF2FF),
                            foregroundColor: const Color(0xFF3730A3),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                          ),
                          child: Text('Reschedule', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      SizedBox(
                        height: 28.h,
                        child: OutlinedButton(
                          onPressed: () => CancelBookingDialog.show(context, b),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFBE123C),
                            side: const BorderSide(color: Color(0xFFFECDD3)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                          ),
                          child: Text('Cancel Spot', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──── 2. LISTINGS TAB ────
  Widget _buildListingsTab(List<Property> myProperties) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My Published / Submitted Properties For Sale or Lease',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                  Text('All added properties go directly to the Super Admin queue where they are analyzed.',
                      style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
                ],
              ),
            ),
            SizedBox(
              height: 32.h,
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _activeTab = 'add_property'),
                icon: Icon(Icons.add, size: 13.w),
                label: Text('Lease or Sell New', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              ),
            ),
          ],
        ),
        16.verticalSpace,
        if (myProperties.isEmpty)
          _buildEmptyState('🏗️', 'No Active Property Listings',
              'You haven\'t added any real estate assets or commercial structures yet.')
        else
          Wrap(
            spacing: 16.w,
            runSpacing: 16.h,
            children: myProperties.map((p) => _buildListingCard(p)).toList(),
          ),
      ],
    );
  }

  Widget _buildListingCard(Property p) {
    return Container(
      width: Responsive.cardWidth(context),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: p.isVerified ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    p.isVerified ? '✓ Published Live' : '★ Pending Admin Review',
                    style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w800,
                        color: p.isVerified ? const Color(0xFF047857) : const Color(0xFFB45309),
                        fontFamily: 'monospace'),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  showDialog(context: context, builder: (_) => AlertDialog(
                    title: const Text('Delete Listing'),
                    content: const Text('Are you sure you want to completely erase this listing from search records?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      TextButton(onPressed: () {
                        context.read<CatalogBloc>().add(CatalogDeleteProperty(propertyId: p.id));
                        Navigator.pop(context);
                      }, child: const Text('Delete')),
                    ],
                  ));
                },
                child: Icon(Icons.delete_outline, size: 14.w, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
          8.verticalSpace,
          AspectRatio(
            aspectRatio: 2.8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: CachedNetworkImage(
                imageUrl: p.image, width: double.infinity, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(color: const Color(0xFFF8FAFC), child: Icon(Icons.business, color: const Color(0xFFCBD5E1))),
              ),
            ),
          ),
          8.verticalSpace,
          Text(p.name, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('${p.category.name} • ${p.subtype}',
              style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8), fontFamily: 'monospace', letterSpacing: 0.5)),
          4.verticalSpace,
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 10.w, color: const Color(0xFF94A3B8)),
              4.horizontalSpace,
              Expanded(child: Text('${p.address}, ${p.area}, ${p.city}', style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          8.verticalSpace,
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8.r), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text('Valuation:', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B), fontFamily: 'monospace'))),
                Text('₹${p.price.toInt()}', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF047857), fontFamily: 'monospace')),
              ],
            ),
          ),
          12.verticalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Prospect Site visits', style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF64748B), letterSpacing: 1)),
              4.verticalSpace,
              ..._inquiries.where((i) => i.propertyId == p.id).map((i) => Padding(
                padding: EdgeInsets.only(bottom: 6.h),
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i.userName} (${i.userPhone})', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${i.category} — ${i.message}', style: TextStyle(fontSize: 9.sp, color: const Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('Preferred: ${i.preferredDate}', style: TextStyle(fontSize: 9.sp, color: const Color(0xFF94A3B8), fontFamily: 'monospace')),
                    ],
                  ),
                ),
              )),
              if (_inquiries.where((i) => i.propertyId == p.id).isEmpty)
                Text('No active inquiries booked yet', style: TextStyle(fontSize: 10.sp, fontStyle: FontStyle.italic, color: const Color(0xFF94A3B8))),
            ],
          ),
          12.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: Responsive.buttonHeight(context).h,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PropertyDetailsPage(property: p))),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              child: Text('View Listing Detail Page', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // ──── 3. ADD PROPERTY TAB ────
  Widget _buildAddPropertyTab() {
    if (_formSubmitted) {
      return Column(
        children: [
          Container(
            width: 48.w, height: 48.w,
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5), shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: const Icon(Icons.check_rounded, color: Color(0xFF059669)),
          ),
          16.verticalSpace,
          Text('Listing Successfully Sent to Audit Stack!',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          8.verticalSpace,
          Text('Your real estate parameters have been saved. Our auditors will review and publish within 2 hours.',
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B))),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lease Coworking Hub or Sell Residential/Commercial Property',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            Text('Upload legal ownership papers, local licenses and high fidelity photos.',
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B))),
          ],
        ),
        20.verticalSpace,
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 500;
            return Column(
              children: [
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildFormField('Property / Office Complex Name', _formTitle, (v) => _formTitle = v, 'e.g. VSP Cyber heights Workspace')),
                      12.horizontalSpace,
                      Expanded(child: _buildCategorySelector()),
                    ],
                  )
                else ...[
                  _buildFormField('Property / Office Complex Name', _formTitle, (v) => _formTitle = v, 'e.g. VSP Cyber heights Workspace'),
                  12.verticalSpace,
                  _buildCategorySelector(),
                ],
                12.verticalSpace,
                if (isWide)
                  Row(
                    children: [
                      Expanded(child: _buildCountrySelector()),
                      12.horizontalSpace,
                      Expanded(child: _buildSubtypeSelector()),
                    ],
                  )
                else ...[
                  _buildCountrySelector(),
                  12.verticalSpace,
                  _buildSubtypeSelector(),
                ],
                12.verticalSpace,
                if (isWide)
                  Row(
                    children: [
                      Expanded(child: _buildRegionSelector()),
                      12.horizontalSpace,
                      Expanded(child: _buildCityAreaSelector()),
                    ],
                  )
                else ...[
                  _buildRegionSelector(),
                  12.verticalSpace,
                  _buildCityAreaSelector(),
                ],
                12.verticalSpace,
                if (isWide)
                  Row(
                    children: [
                      Expanded(child: _buildFormField('Valuation / Offering price (₹)', _formPrice.toString(), (v) => _formPrice = double.tryParse(v) ?? 500, 'Price index value', isNumber: true)),
                      if (_formCategory == 'coworking' || _formSubtype == 'Office Spaces') ...[
                        12.horizontalSpace,
                        Expanded(child: _buildFormField('Seating Capacity Limit', _formCapacity.toString(), (v) => _formCapacity = int.tryParse(v) ?? 10, '', isNumber: true)),
                      ],
                    ],
                  )
                else ...[
                  _buildFormField('Valuation / Offering price (₹)', _formPrice.toString(), (v) => _formPrice = double.tryParse(v) ?? 500, 'Price index value', isNumber: true),
                  if (_formCategory == 'coworking' || _formSubtype == 'Office Spaces') ...[
                    12.verticalSpace,
                    _buildFormField('Seating Capacity Limit', _formCapacity.toString(), (v) => _formCapacity = int.tryParse(v) ?? 10, '', isNumber: true),
                  ],
                ],
                12.verticalSpace,
                _buildFormField('Complete Physical Street Address', _formAddress, (v) => _formAddress = v, 'e.g. 5th Corporate Block, Phase II', maxLines: 2),
                12.verticalSpace,
                _buildDescriptionField(),
                16.verticalSpace,
                _buildUploadSection(),
                16.verticalSpace,
                _buildAmenitiesGrid(),
                20.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formTitle.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kindly fill in the title, local address, and property brief.')));
                        return;
                      }
                      if (_formAddress.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kindly fill in the title, local address, and property brief.')));
                        return;
                      }
                      if (_formDescription.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kindly fill in the title, local address, and property brief.')));
                        return;
                      }
                      final user = context.read<AuthBloc>().state.user;
                      final newProperty = Property(
                        id: 'user-prop-${DateTime.now().millisecondsSinceEpoch}',
                        name: _formTitle.trim(),
                        address: _formAddress.trim(),
                        country: _formCountry,
                        state: _formState,
                        city: _formCity,
                        area: _formArea,
                        category: PropertyCategory.values.firstWhere(
                          (c) => c.name == _formCategory,
                          orElse: () => PropertyCategory.coworking,
                        ),
                        subtype: _formSubtype,
                        price: _formPrice,
                        seatingCapacity: _formCapacity,
                        image: _formImage,
                        images: [_formImage, 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=400&h=200&q=80'],
                        description: _formDescription.trim(),
                        amenities: List.from(_formAmenities),
                        isVerified: false,
                        ownerName: user?.name ?? 'Unknown',
                        ownerEmail: user?.email ?? '',
                        ownerPhone: user?.phone ?? '',
                        ownerId: user?.id ?? '',
                        createdAt: DateTime.now().toIso8601String().split('T')[0],
                        rating: 5.0,
                        documentUrl: _formDocUploaded ? 'deed-${DateTime.now().millisecondsSinceEpoch}.pdf' : null,
                        reviewsCount: 0,
                      );
                      setState(() {
                        _formSubmitted = true;
                      });
                      context.read<CatalogBloc>().add(CatalogAddProperty(property: newProperty));
                      Future.delayed(const Duration(milliseconds: 1500), () {
                        if (mounted) {
                          setState(() {
                            _formSubmitted = false;
                            _formTitle = '';
                            _formAddress = '';
                            _formDescription = '';
                            _formAmenities = ['WiFi', 'Air Conditioning'];
                            _formDocUploaded = false;
                            _formMediaUploaded = false;
                            _activeTab = 'listings';
                          });
                        }
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text('Submit Listing for Super Admin Verification Approval',
                        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ──── 4. FAVORITES TAB ────
  Widget _buildFavoritesTab() {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, catalogState) {
        final favProperties = catalogState.properties
            .where((p) => catalogState.favorites.contains(p.id))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Starred Property Listings',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            16.verticalSpace,
            if (favProperties.isEmpty)
              _buildEmptyState('❤️', 'No Loved Properties Yet',
                  'Click the star/compare icon on any property card to save assets to this quick access board.')
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: Responsive.gridColumns(context).clamp(2, 4),
                  crossAxisSpacing: 16.w,
                  mainAxisSpacing: 16.h,
                  mainAxisExtent: 220.h,
                ),
                itemCount: favProperties.length,
                itemBuilder: (_, i) => _buildFavCard(favProperties[i]),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFavCard(Property p) {
    final isUSD = p.country == 'USA';
    final currency = isUSD ? '\$' : '₹';
    final priceStr = isUSD
        ? '${p.price.toInt()}'
        : '${p.price.toInt()}';
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(4.r)),
                child: Text(p.subtype, style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155), fontFamily: 'monospace')),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  context.read<CatalogBloc>().add(CatalogToggleFavorite(
                    userId: 'user1',
                    propertyId: p.id,
                  ));
                },
                child: Icon(Icons.delete_outline, size: 14.w, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
          8.verticalSpace,
          Text(p.name, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          4.verticalSpace,
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 10.w, color: const Color(0xFF94A3B8)),
              4.horizontalSpace,
              Text('${p.city}, ${p.country}', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
            ],
          ),
          8.verticalSpace,
          Text('$currency$priceStr', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'monospace')),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 28.h,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PropertyDetailsPage(property: p),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              child: Text('Check Live Slots & Details', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // ──── 5. TRANSACTIONS TAB ────
  Widget _buildTransactionsTab(List<Booking> myBookings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment History & Rent Invoice Ledger',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        16.verticalSpace,
        if (myBookings.isEmpty)
          _buildEmptyState('💳', 'No Transactions Logged', 'No payment histories or generated invoice records were detected.')
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                headingRowHeight: 44.h,
                dataRowMinHeight: 48.h,
                dataRowMaxHeight: 56.h,
                columnSpacing: 24.w,
                horizontalMargin: 16.w,
                columns: [
                  DataColumn(label: Text('Receipt ID', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)))),
                  DataColumn(label: Text('Property Spot', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)))),
                  DataColumn(label: Text('Logged Date', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)))),
                  DataColumn(label: Text('Method', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)))),
                  DataColumn(label: Text('Payment Status', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)))),
                  DataColumn(label: Text('Invoice Total', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))), numeric: true),
                ],
                rows: myBookings.map((b) => DataRow(cells: [
                  DataCell(Text(b.id, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: AppColors.primary, fontFamily: 'monospace'))),
                  DataCell(Text(b.propertyName, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF1E293B)))),
                  DataCell(Text(b.bookingDate, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B), fontFamily: 'monospace'))),
                  DataCell(Text(b.paymentMethod.name, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: const Color(0xFF475569)))),
                  DataCell(_buildPaymentBadge(b.paymentStatus)),
                  DataCell(Text('${b.paymentMethod == PaymentMethod.creditCard ? '\$' : '₹'}${b.totalAmount.toInt()}', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B), fontFamily: 'monospace'))),
                ])).toList(),
              ),
            ),
          ),
      ],
    );
  }

  // ──── 6. SUBSCRIPTIONS TAB ────
  Widget _buildSubscriptionsTab() {
    final user = context.watch<AuthBloc>().state.user;
    return Column(
      children: [
        if (_upgradeMessage.isNotEmpty) _buildUpgradeBanner(),
        if (user != null) _buildCurrentPlanHeader(user),
        20.verticalSpace,
        _buildBillingToggle(),
        16.verticalSpace,
        Wrap(
          spacing: 24.w,
          runSpacing: 24.h,
          children: [
            _buildPlanCard(
              name: 'Coworker Basic',
              emoji: '💻',
              price: '₹0',
              period: 'permanent',
              features: ['Standard desk availability bookings', 'Basic physical room inspections', 'Publish 1 digital property listings'],
              missingFeatures: ['Priority verification within 1 hour', 'Auto-applied 10% workspace discounts'],
              isCurrent: (user?.subscriptionPlan?.name ?? 'free') == 'free',
              isPopular: false,
              onUpgrade: null,
              currentLabel: 'Current Active',
              accentColor: const Color(0xFF64748B),
            ),
            _buildPlanCard(
              name: 'Executive Elite Pass',
              emoji: '⭐',
              price: _billingCycle == _BillingCycle.yearly ? '₹1,999' : '₹2,499',
              period: _billingCycle == _BillingCycle.yearly ? 'mo (Billed annually)' : 'month',
              features: ['10% Off Auto-applied desk entries', 'Unlimited custom property listings', 'Rapid verification tags (under 1hr)', 'Executive business lounge logins', 'Free standard legal contract formats'],
              missingFeatures: [],
              isCurrent: user?.subscriptionPlan?.name == 'executivePass',
              isPopular: true,
              onUpgrade: () => setState(() { _checkoutPlan = 'Executive Pass'; _upgradeMessage = ''; }),
              currentLabel: 'Active Elite Member',
              accentColor: AppColors.primary,
            ),
            _buildPlanCard(
              name: 'Corporate VIP Pass',
              emoji: '👑',
              price: _billingCycle == _BillingCycle.yearly ? '₹6,399' : '₹7,999',
              period: _billingCycle == _BillingCycle.yearly ? 'mo (Billed annually)' : 'month',
              features: ['20% Off All meeting & conference spaces', 'Exclusive Verified Owner-Seller Badge', 'Dedicated phone & business address records', 'On-site physical VIP lounge check-ins', 'VIP corporate lobby signage setups'],
              missingFeatures: [],
              isCurrent: user?.subscriptionPlan?.name == 'corporateVIP',
              isPopular: false,
              onUpgrade: () => setState(() { _checkoutPlan = 'Corporate VIP'; _upgradeMessage = ''; }),
              currentLabel: 'Corporate VIP Activated',
              accentColor: const Color(0xFF0F172A),
            ),
          ],
        ),
        if (_checkoutPlan != null) _buildCheckoutSection(),
      ],
    );
  }

  Widget _buildCurrentPlanHeader(UserProfile user) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -48.w, bottom: -48.h,
            child: Container(
              width: 176.w, height: 176.w,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: Container()),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1B4B).withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(50.r),
                  border: Border.all(color: const Color(0xFF3730A3).withValues(alpha: 0.5)),
                ),
                child: Text('CURRENT ACTIVE PASS', style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF818CF8), letterSpacing: 2)),
              ),
              12.verticalSpace,
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '${user.subscriptionPlan?.name ?? 'Free'} Plan Workspace',
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800, color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  8.horizontalSpace,
                  Container(width: 8.w, height: 8.w, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF34D399)),
                    child: _PulsingWidget()),
                ],
              ),
              8.verticalSpace,
              Text(
                'Plan expires: ${user.subscriptionExpires ?? 'Permanent Lifetime Access'}',
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFF94A3B8)),
              ),
              12.verticalSpace,
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFF334155).withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    const Text('⭐', style: TextStyle(fontSize: 16)),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        _benefitsText(user.subscriptionPlan?.name ?? ''),
                        style: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _benefitsText(String plan) {
    switch (plan) {
      case 'Corporate VIP':
        return 'You have activated premium Corporate high-flyer VIP access. All 20% flat meeting room bookings and prioritized admin lease services are ready.';
      case 'Executive Pass':
        return 'You are currently enjoying the Executive Elite Pass benefits, receiving a 10% auto-applied discount and priority service tags.';
      default:
        return 'Browse and inquire on unlimited listings. Upgrade below to unlock premium coworking desk reservation discounts and direct compliance proofs.';
    }
  }

  Widget _buildBillingToggle() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 500;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select VSP Membership Tier Matrix', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                    Text('Upgrading applies instant discount calculations during coworking checkout.', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
                  ],
                ),
              ),
              SizedBox(width: 16.w),
              _buildToggleButtons(),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select VSP Membership Tier Matrix', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            Text('Upgrading applies instant discount calculations during coworking checkout.', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
            12.verticalSpace,
            _buildToggleButtons(),
          ],
        );
      },
    );
  }

  Widget _buildToggleButtons() {
    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleBtn(label: 'Monthly Cycle', isSelected: _billingCycle == _BillingCycle.monthly, onTap: () => setState(() => _billingCycle = _BillingCycle.monthly)),
          4.horizontalSpace,
          _ToggleBtn(
            label: 'Annually',
            isSelected: _billingCycle == _BillingCycle.yearly,
            onTap: () => setState(() => _billingCycle = _BillingCycle.yearly),
            badge: 'SAVE 20%',
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutSection() {
    final isExec = _checkoutPlan == 'Executive Pass';
    final basePrice = isExec
        ? (_billingCycle == _BillingCycle.yearly ? 23988 : 2499)
        : (_billingCycle == _BillingCycle.yearly ? 76788 : 7999);
    final tax = (basePrice * 0.18).round();
    final total = basePrice + tax;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 24.h),
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text('VSP Checkout Secure: Upgrading to $_checkoutPlan',
                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
              TextButton(
                onPressed: () => setState(() => _checkoutPlan = null),
                child: const Text('Cancel'),
              ),
            ],
          ),
          16.verticalSpace,
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 500;
              return Column(
                children: [
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildBillingSummary(basePrice, tax, total)),
                        24.horizontalSpace,
                        Expanded(child: _buildPaymentForm()),
                      ],
                    )
                  else ...[
                    _buildBillingSummary(basePrice, tax, total),
                    16.verticalSpace,
                    _buildPaymentForm(),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBillingSummary(int basePrice, int tax, int total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SUBSCRIPTION BILLING STATEMENT',
            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 1, fontFamily: 'monospace')),
        12.verticalSpace,
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              _billRow('Upgrade Option Model:', _checkoutPlan!),
              8.verticalSpace,
              _billRow('Payment Interval:', _billingCycle == _BillingCycle.yearly ? 'Yearly pass (save 20%)' : 'Monthly bill Cycle'),
              8.verticalSpace,
              Container(height: 1, color: const Color(0xFFE2E8F0)),
              8.verticalSpace,
              _billRow('Base Plan Price:', '₹$basePrice'),
              4.verticalSpace,
              _billRow('Tax Breakdown (GST 18%):', '₹$tax'),
              8.verticalSpace,
              Container(height: 1, color: const Color(0xFFE2E8F0)),
              8.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Aggregate Charge (Net):', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                  Text('₹$total', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'monospace')),
                ],
              ),
            ],
          ),
        ),
        12.verticalSpace,
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF).withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFC7D2FE)),
          ),
          child: Text(
            '💡 Simulated Corporate Ledger Notes: No actual charges will be post-drafted. The workspace active credentials will upgrade immediately upon checking the checkout gate below.',
            style: TextStyle(fontSize: 10.sp, color: const Color(0xFF3730A3)),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PAYMENT OPTIONS',
            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 1, fontFamily: 'monospace')),
        12.verticalSpace,
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 16.w) / 3;
            return Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              alignment: WrapAlignment.start,
              children: [
                SizedBox(width: itemWidth.clamp(100.w, 180.w), child: _PayMethodBtn('📱 UPI Web', _CheckoutPaymentMethod.upi, onTap: () => setState(() => _checkoutPayment = _CheckoutPaymentMethod.upi))),
                SizedBox(width: itemWidth.clamp(100.w, 180.w), child: _PayMethodBtn('💳 Card', _CheckoutPaymentMethod.creditCard, onTap: () => setState(() => _checkoutPayment = _CheckoutPaymentMethod.creditCard))),
                SizedBox(width: itemWidth.clamp(100.w, 180.w), child: _PayMethodBtn('🏦 Bank Portal', _CheckoutPaymentMethod.netBanking, onTap: () => setState(() => _checkoutPayment = _CheckoutPaymentMethod.netBanking))),
              ],
            );
          },
        ),
        12.verticalSpace,
        if (_checkoutPayment == _CheckoutPaymentMethod.upi)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Custom UPI Identifier', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 1)),
              4.verticalSpace,
              TextField(
                onChanged: (v) => _paymentUpiId = v,
                decoration: InputDecoration(
                  hintText: 'e.g. user@ybl, shaik@okhdfc',
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                ),
                style: TextStyle(fontSize: 12.sp, fontFamily: 'monospace'),
              ),
            ],
          ),
        if (_checkoutPayment == _CheckoutPaymentMethod.creditCard)
          Column(
            children: [
              TextField(
                onChanged: (v) => _paymentCardNumber = v,
                decoration: InputDecoration(
                  hintText: '4111 2222 3333 4444',
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                ),
                style: TextStyle(fontSize: 12.sp, fontFamily: 'monospace'),
              ),
              8.verticalSpace,
              Row(
                children: [
                  Expanded(child: TextField(
                    decoration: InputDecoration(hintText: '12/28', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                    style: TextStyle(fontSize: 12.sp, fontFamily: 'monospace'),
                  )),
                  8.horizontalSpace,
                  Expanded(child: TextField(
                    obscureText: true,
                    decoration: InputDecoration(hintText: '***', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                    style: TextStyle(fontSize: 12.sp, fontFamily: 'monospace'),
                  )),
                ],
              ),
            ],
          ),
        if (_checkoutPayment == _CheckoutPaymentMethod.netBanking)
          DropdownButtonFormField<String>(
            value: 'HDFC Infinite Corporate Netbanking',
            decoration: InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
            items: ['HDFC Infinite Corporate Netbanking', 'ICICI Commercial Corporate API', 'State Bank of India Corporate portal', 'Chase Business Commerce Hub'].map((b) =>
              DropdownMenuItem(value: b, child: Text(b, style: TextStyle(fontSize: 12.sp)))).toList(),
            onChanged: (_) {},
          ),
        16.verticalSpace,
        SizedBox(
          width: double.infinity,
          height: 44.h,
          child: ElevatedButton(
            onPressed: _submittingUpgrade ? null : () {
              if ((_checkoutPayment == _CheckoutPaymentMethod.creditCard && _paymentCardNumber.isEmpty) ||
                  (_checkoutPayment == _CheckoutPaymentMethod.upi && _paymentUpiId.isEmpty)) return;
              setState(() => _submittingUpgrade = true);
              final plan = _checkoutPlan == 'Executive Pass'
                  ? SubscriptionPlan.executivePass
                  : SubscriptionPlan.corporateVIP;
              final user = context.read<AuthBloc>().state.user;
              if (user != null) {
                context.read<AuthBloc>().add(AuthUpdateProfile(
                  profile: user.copyWith(
                    subscriptionPlan: plan,
                    subscriptionExpires: DateTime.now().add(const Duration(days: 365)).toIso8601String(),
                  ),
                ));
              }
              Future.delayed(const Duration(milliseconds: 1200), () {
                setState(() {
                  _submittingUpgrade = false;
                  _upgradeMessage = 'Successfully upgraded to the high-standard $_checkoutPlan! All priority features and workspace discount rates are instantly unlocked.';
                  _checkoutPlan = null;
                  _paymentCardNumber = '';
                  _paymentUpiId = '';
                });
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(_submittingUpgrade ? 'Logging secure transaction with VSP ledger...' : 'Pay & Synchronize Membership',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  // ──── MODALS ────

  Widget _buildInvoiceModal() {
    final b = _invoiceBooking;
    if (b == null) return const SizedBox.shrink();
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Container(
              margin: EdgeInsets.all(24.w),
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.account_balance_rounded, size: 18.w, color: AppColors.primary),
                          8.horizontalSpace,
                          Text('INVOICE ENTRY RECEIPT',
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B), letterSpacing: 1, fontFamily: 'monospace')),
                        ],
                      ),
                      IconButton(icon: Icon(Icons.close, size: 16.w), onPressed: () => setState(() => _invoiceBooking = null)),
                    ],
                  ),
                  16.verticalSpace,
                  Container(
                    width: double.infinity,
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16.r), border: Border.all(color: const Color(0xFFE2E8F0))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('VSP COWORKING SPACE LTD', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.primary)),
                              Text('Madhapur Corporate Highway Corridor, Hyd, IN', style: TextStyle(fontSize: 9.sp, color: const Color(0xFF64748B))),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('INVOICE NO: ${b.id}', style: TextStyle(fontSize: 9.sp, color: const Color(0xFF64748B))),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(2.r)),
                                child: Text('Paid Receipt', style: TextStyle(fontSize: 8.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
                              ),
                            ],
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('BILLED TO:', style: TextStyle(fontSize: 8.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 1)),
                                Text(b.userName, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                                Text(b.userEmail, style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B))),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('PAYMENT REFERENCE:', style: TextStyle(fontSize: 8.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 1)),
                              Text('Method: ${b.paymentMethod.name}', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: const Color(0xFF475569))),
                              Text('Date: ${b.bookingDate}', style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B))),
                            ],
                          ),
                        ],
                      ),
                      12.verticalSpace,
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)), bottom: BorderSide(color: Color(0xFFE2E8F0)))),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Description / Asset', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                                Text('Total Amount', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                              ],
                            ),
                            8.verticalSpace,
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(b.propertyName, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                                      Text(b.propertyAddress, style: TextStyle(fontSize: 9.sp, fontStyle: FontStyle.italic, color: const Color(0xFF64748B))),
                                      Text('Scheduled Spot Date: ${b.date} (${b.timeSlot})', style: TextStyle(fontSize: 9.sp, color: AppColors.primary)),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text('₹${b.subtotal.toInt()}', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'monospace'), textAlign: TextAlign.right),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      12.verticalSpace,
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8.r), border: Border.all(color: const Color(0xFFE2E8F0))),
                        child: Column(
                          children: [
                            _billRow('Subtotal:', '₹${b.subtotal.toInt()}'),
                            4.verticalSpace,
                            _billRow('Tax & CGST (18% included):', '₹${b.taxes.toInt()}'),
                            4.verticalSpace,
                            Container(height: 1, color: const Color(0xFFE2E8F0)),
                            4.verticalSpace,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Authorized Net Total:', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                                Text('₹${b.totalAmount.toInt()}', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'monospace')),
                              ],
                            ),
                          ],
                        ),
                      ),
                      12.verticalSpace,
                      Center(
                        child: Text('Thank you for selecting VSP Coworking Hub network resources.',
                            style: TextStyle(fontSize: 8.sp, color: const Color(0xFF94A3B8))),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: () => setState(() => _invoiceBooking = null), child: Text('Dismiss View', style: TextStyle(fontSize: 12.sp)))),
                    8.horizontalSpace,
                    Expanded(child: ElevatedButton.icon(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulating dynamic print / download to local machine files!'))),
                      icon: Icon(Icons.download, size: 13.w),
                      label: Text('Simulate Print PDF', style: TextStyle(fontSize: 12.sp)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    )),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

  // ──── HELPERS ────
  Widget _buildEmptyState(String emoji, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(40.w),
      child: Column(
        children: [
          Text(emoji, style: TextStyle(fontSize: 32.sp)),
          12.verticalSpace,
          Text(title, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B))),
          8.verticalSpace,
          Text(subtitle, style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B)), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildFormField(String label, String value, ValueChanged<String> onChanged, String hint, {bool isNumber = false, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        4.verticalSpace,
        TextField(
          onChanged: onChanged,
          maxLines: maxLines,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            filled: true, fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          ),
          style: TextStyle(fontSize: 12.sp),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Offer Category Type', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        4.verticalSpace,
        DropdownButtonFormField<String>(
          value: _formCategory,
          decoration: _ddDecoration(),
          items: [
            const DropdownMenuItem(value: 'coworking', child: Text('Coworking Space Booking Offering')),
            const DropdownMenuItem(value: 'buy_residential', child: Text('Buy Residential Property')),
            const DropdownMenuItem(value: 'buy_commercial', child: Text('Buy Commercial Asset')),
            const DropdownMenuItem(value: 'rent_commercial', child: Text('Lease/Rent Commercial Premises')),
          ],
          onChanged: (v) {
            setState(() {
              _formCategory = v!;
              _syncDefaults();
            });
          },
        ),
      ],
    );
  }

  Widget _buildCountrySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Target Country', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        4.verticalSpace,
        Row(
          children: [
            Expanded(child: _CountryBtn('India 🇮🇳', _formCountry == 'India', () => _handleCountry('India'))),
            8.horizontalSpace,
            Expanded(child: _CountryBtn('USA 🇺🇸', _formCountry == 'USA', () => _handleCountry('USA'))),
          ],
        ),
      ],
    );
  }

  Widget _buildSubtypeSelector() {
    final subtypes = _formCategory == 'buy_residential'
        ? ['Apartment', 'Villa', 'Independent House', 'Plot']
        : _formCategory == 'buy_commercial'
            ? ['Office Space', 'Commercial Building', 'Retail Shop', 'Warehouse', 'Business Center', 'Commercial Plot']
            : _formCategory == 'rent_commercial'
                ? ['Office Spaces', 'Coworking Spaces', 'Meeting Rooms', 'Conference Rooms', 'Commercial Buildings', 'Retail Spaces', 'Warehouses', 'Business Centers']
                : ['Hot Desk', 'Dedicated Desk', 'Private Cabin', 'Meeting Room', 'Conference Room', 'Event Space'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sub-Category Variant', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        4.verticalSpace,
        DropdownButtonFormField<String>(
          value: _formSubtype,
          decoration: _ddDecoration(),
          items: subtypes.map((s) => DropdownMenuItem(value: s, child: Text(s, style: TextStyle(fontSize: 12.sp)))).toList(),
          onChanged: (v) => setState(() => _formSubtype = v!),
        ),
      ],
    );
  }

  Widget _buildRegionSelector() {
    final isIndia = _formCountry == 'India';
    final regions = isIndia
        ? ['Hyderabad', 'Bengaluru', 'Pune', 'Delhi', 'Mumbai']
        : ['Texas', 'Michigan'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('State / Region Hub', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        4.verticalSpace,
        DropdownButtonFormField<String>(
          value: _formState,
          decoration: _ddDecoration(),
          items: regions.map((r) => DropdownMenuItem(value: r, child: Text(r, style: TextStyle(fontSize: 12.sp)))).toList(),
          onChanged: (v) => setState(() { _formState = v!; _syncLocation(); }),
        ),
      ],
    );
  }

  Widget _buildCityAreaSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_formCountry == 'USA' ? 'City' : 'Neighborhood Area',
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        4.verticalSpace,
        DropdownButtonFormField<String>(
          value: _formCountry == 'USA' ? _formCity : _formArea,
          decoration: _ddDecoration(),
          items: (_getLocations() ?? ['Gachibowli']).map((a) => DropdownMenuItem(value: a, child: Text(a, style: TextStyle(fontSize: 12.sp)))).toList(),
          onChanged: (v) {
            setState(() {
              if (_formCountry == 'USA') _formCity = v!;
              else _formArea = v!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detailed Description & Specifications', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        4.verticalSpace,
        TextField(
          onChanged: (v) => _formDescription = v,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Highlight structural materials, local connectivity, power setups...',
            filled: true, fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            contentPadding: EdgeInsets.all(12.w),
          ),
          style: TextStyle(fontSize: 12.sp),
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return Row(
      children: [
        Expanded(child: _buildUploadBox(
          icon: Icons.image_outlined,
          label: 'Corporate Photos & Virtual Videos',
          uploaded: _formMediaUploaded,
          fileName: 'vsp_banner.png',
          onUpload: () => setState(() { _formMediaUploaded = true; _formImage = 'https://images.unsplash.com/photo-1554469384-e58fac16e23a?auto=format&fit=crop&w=800&q=80'; }),
        )),
        12.horizontalSpace,
        Expanded(child: _buildUploadBox(
          icon: Icons.description_outlined,
          label: 'Legal Documents & Ownership Proof',
          uploaded: _formDocUploaded,
          fileName: 'VSP_OWNERSHIP_AUDIT_VERIFICATION.pdf',
          onUpload: () => setState(() { _formDocUploaded = true; }),
        )),
      ],
    );
  }

  Widget _buildUploadBox({required IconData icon, required String label, required bool uploaded, required String fileName, required VoidCallback onUpload}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22.w, color: AppColors.primary),
          8.verticalSpace,
          Text(label, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
          8.verticalSpace,
          if (uploaded)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 14.w, color: const Color(0xFF059669)),
                4.horizontalSpace,
                Text('Uploaded: $fileName', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: const Color(0xFF059669))),
              ],
            )
          else
            SizedBox(
              height: 28.h,
              child: OutlinedButton(
                onPressed: onUpload,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: Color(0xFFC7D2FE)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                ),
                child: Text('Simulate Upload', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Asset Amenities Included', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569))),
        8.verticalSpace,
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: _amenitiesList.map((am) {
            final hasIt = _formAmenities.contains(am);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (hasIt) _formAmenities.remove(am);
                  else _formAmenities.add(am);
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: hasIt ? const Color(0xFFEEF2FF) : Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: hasIt ? const Color(0xFFC7D2FE) : const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(am, style: TextStyle(fontSize: 11.sp,
                        color: hasIt ? const Color(0xFF4338CA) : const Color(0xFF64748B),
                        fontWeight: hasIt ? FontWeight.w600 : FontWeight.normal)),
                    4.horizontalSpace,
                    Text(hasIt ? '✓' : '•', style: TextStyle(fontSize: 11.sp, color: hasIt ? const Color(0xFF4338CA) : const Color(0xFFCBD5E1))),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String name,
    required String emoji,
    required String price,
    required String period,
    required List<String> features,
    required List<String> missingFeatures,
    required bool isCurrent,
    required bool isPopular,
    required VoidCallback? onUpgrade,
    required String currentLabel,
    required Color accentColor,
  }) {
    return Container(
      width: Responsive.cardWidth(context),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: isCurrent ? AppColors.primary : const Color(0xFFE2E8F0), width: isCurrent ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isPopular && !isCurrent)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(50.r)),
                  child: Text('POPULAR', style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                ),
              if (isCurrent)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(50.r), border: Border.all(color: const Color(0xFFC7D2FE))),
                  child: Text('Active Pass', style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 1)),
                ),
              if (!isPopular && !isCurrent) const SizedBox(),
            ],
          ),
          12.verticalSpace,
          Text(emoji, style: TextStyle(fontSize: 18.sp)),
          4.verticalSpace,
          Text(name, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)), maxLines: 1, overflow: TextOverflow.ellipsis),
          4.verticalSpace,
          Text(price, style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w900, fontFamily: 'monospace', color: const Color(0xFF0F172A))),
          Flexible(child: Text('/ $period', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8)), maxLines: 1, overflow: TextOverflow.ellipsis)),
          12.verticalSpace,
          ...features.map((f) => Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle, size: 14.w, color: const Color(0xFF059669)),
                8.horizontalSpace,
                Expanded(child: Text(f, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF475569)), maxLines: 2, overflow: TextOverflow.ellipsis)),
              ],
            ),
          )),
          ...missingFeatures.map((f) => Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cancel_outlined, size: 14.w, color: const Color(0xFFCBD5E1)),
                8.horizontalSpace,
                Expanded(child: Text(f, style: TextStyle(fontSize: 11.sp, color: const Color(0xFFCBD5E1), decoration: TextDecoration.lineThrough), maxLines: 2, overflow: TextOverflow.ellipsis)),
              ],
            ),
          )),
          12.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: Responsive.buttonHeight(context).h,
            child: ElevatedButton(
              onPressed: isCurrent ? null : onUpgrade,
              style: ElevatedButton.styleFrom(
                backgroundColor: isCurrent ? const Color(0xFFF1F5F9) : accentColor,
                foregroundColor: isCurrent ? const Color(0xFF94A3B8) : Colors.white,
                disabledBackgroundColor: const Color(0xFFF1F5F9),
                disabledForegroundColor: const Color(0xFF94A3B8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text(isCurrent ? currentLabel : (name.contains('Executive') ? 'Upgrade to Executive' : 'Go Corporate VIP'),
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentBadge(PaymentStatus status) {
    final isPaid = status == PaymentStatus.paid;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: isPaid ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          fontSize: 9.sp, fontWeight: FontWeight.bold, fontFamily: 'monospace', letterSpacing: 1,
          color: isPaid ? const Color(0xFF047857) : const Color(0xFFB45309),
        ),
      ),
    );
  }

  Widget _buildUpgradeBanner() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Row(
        children: [
          Container(
            width: 24.w, height: 24.w,
            decoration: BoxDecoration(color: const Color(0xFF059669), shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Membership Upgrade Active!', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: const Color(0xFF064E3B))),
                Text(_upgradeMessage, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF047857))),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _upgradeMessage = ''),
            child: const Icon(Icons.close, size: 16, color: Color(0xFF059669)),
          ),
        ],
      ),
    );
  }

  void _syncDefaults() {
    switch (_formCategory) {
      case 'buy_residential': _formSubtype = 'Apartment'; _formPrice = 8500000; break;
      case 'buy_commercial': _formSubtype = 'Office Space'; _formPrice = 22000000; break;
      case 'rent_commercial': _formSubtype = 'Office Spaces'; _formPrice = 45000; break;
      default: _formSubtype = 'Hot Desk'; _formPrice = 150; break;
    }
  }

  void _handleCountry(String c) {
    _formCountry = c;
    if (c == 'USA') { _formState = 'Texas'; _formCity = 'Houston'; _formArea = 'Downtown'; }
    else { _formState = 'Hyderabad'; _formCity = 'Hyderabad'; _formArea = 'Gachibowli'; }
    setState(() {});
  }

  void _syncLocation() {
    if (_formCountry == 'India') {
      _formCity = _formState;
      _formArea = 'Gachibowli';
    } else {
      _formCity = 'Houston';
    }
  }

  List<String>? _getLocations() {
    // Simplified location data matching the app_constants
    final india = <String, List<String>>{
      'Hyderabad': ['HITEC City', 'Gachibowli', 'Madhapur', 'Kondapur', 'KPHB'],
      'Bengaluru': ['Whitefield', 'MG Road', 'Indiranagar', 'Koramangala', 'JP Nagar'],
      'Pune': ['Hinjewadi', 'Kharadi', 'Viman Nagar', 'Koregaon Park', 'Baner'],
      'Delhi': ['Connaught Place', 'Nehru Place', 'Dwarka', 'Noida', 'Gurgaon'],
      'Mumbai': ['Bandra Kurla Complex', 'Andheri', 'Powai', 'Lower Parel', 'Worli'],
    };
    final usa = <String, List<String>>{
      'Texas': ['Houston', 'San Antonio', 'Dallas', 'Austin', 'Fort Worth'],
      'Michigan': ['Detroit', 'Grand Rapids', 'Warren', 'Sterling Heights', 'Ann Arbor'],
    };
    if (_formCountry == 'India') return india[_formState];
    return usa[_formState];
  }

  InputDecoration _ddDecoration() {
    return InputDecoration(
      filled: true, fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
    );
  }

  Widget _billRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B))),
        Text(value, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B), fontFamily: 'monospace')),
      ],
    );
  }
}

class _PulsingWidget extends StatefulWidget {
  @override
  State<_PulsingWidget> createState() => _PulsingWidgetState();
}

class _PulsingWidgetState extends State<_PulsingWidget> with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() { super.initState(); _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true); }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _c, builder: (_, __) => Container());
  }
}

class _MetricCard extends StatelessWidget {
  final String emoji, label, value;
  final Color bgColor;
  final double? width;
  const _MetricCard({required this.emoji, required this.label, required this.value, required this.bgColor, this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? null,
      constraints: BoxConstraints(minWidth: width == null ? 160.w : double.infinity),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 40.w, height: 40.w,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Center(child: Text(emoji, style: TextStyle(fontSize: 18.sp))),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 1)),
                Text(value, style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String? badge;

  const _ToggleBtn({required this.label, required this.isSelected, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 4)] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold,
                color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B))),
            if (badge != null) ...[
              4.horizontalSpace,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(2.r)),
                child: Text(badge!, style: TextStyle(fontSize: 8.sp, fontWeight: FontWeight.w800, color: AppColors.primary)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CountryBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _CountryBtn(this.label, this.isSelected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0)),
        ),
        child: Text(label, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF475569))),
      ),
    );
  }
}

class _PayMethodBtn extends StatelessWidget {
  final String label;
  final _CheckoutPaymentMethod method;
  final VoidCallback onTap;

  const _PayMethodBtn(this.label, this.method, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final state = context.findAncestorStateOfType<_UserDashboardPageState>();
    final isSelected = state != null && state._checkoutPayment == method;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0)),
        ),
        child: Text(label, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF64748B))),
      ),
    );
  }
}
