import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/location_utils.dart';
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
    ownerName: 'Shaik Shareef', ownerEmail: 'shareefshaik2845@gmail.com',
    ownerPhone: '8106384830', ownerId: 'usr-1', createdAt: '2025-05-10',
    rating: 4.5, reviewsCount: 12,
  ),
  Property(
    id: 'user-prop-2', name: 'Prime Orchid Apartments',
    address: 'Banjara Hills', country: 'India', state: 'Telangana',
    city: 'Hyderabad', area: 'Banjara Hills', category: PropertyCategory.coworking,
    subtype: 'Private Cabin', price: 8500000, seatingCapacity: null,
    image: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=400&h=200&q=80',
    images: [], description: 'Premium residential apartment', amenities: ['Security', 'Parking', 'Power Backup'],
    isVerified: false, ownerName: 'Shaik Shareef', ownerEmail: 'shareefshaik2845@gmail.com',
    ownerPhone: '8106384830', ownerId: 'usr-1', createdAt: '2025-06-01',
    rating: 4.0, reviewsCount: 3,
  ),
];

final _initialBookings = [
  Booking(
    id: 'VSP-BOOK-48291', propertyId: 'prop-1',
    propertyName: 'Innov8 Coworking HITEC City', propertyImage: '',
    propertyAddress: 'HITEC City, Hyderabad', userId: 'usr-1',
    userName: 'Shaik Shareef', userPhone: '8106384830',
    userEmail: 'shareefshaik2845@gmail.com', date: 'Jun 15, 2025',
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
    userName: 'Shaik Shareef', userPhone: '8106384830',
    userEmail: 'shareefshaik2845@gmail.com', date: 'Jun 20, 2025',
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
    Inquiry(id: 'inq-2', propertyId: 'user-prop-1', userName: 'Priya Kapoor', userPhone: '8106384830', category: 'Hot Desk', message: 'Need 2 hot desks for 3 months.', preferredDate: '2025-06-20'),
  ];

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    context.read<CatalogBloc>().add(const CatalogLoad(userId: 'user1'));
  }

  Booking? _invoiceBooking;
  _BillingCycle _billingCycle = _BillingCycle.monthly;
  String? _checkoutPlan;
  _CheckoutPaymentMethod _checkoutPayment = _CheckoutPaymentMethod.upi;
  String _paymentCardNumber = '';
  String _paymentUpiId = '';
  bool _submittingUpgrade = false;
  String _upgradeMessage = '';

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
  String _formDocName = 'VSP_OWNERSHIP_PROOF.pdf';
  bool _formMediaUploaded = false;
  bool _formSubmitted = false;

  int _verifiedCount(List<Property> properties) => properties.where((p) => p.isVerified).length;

  final List<_DashboardTab> _tabs = const [
    _DashboardTab('bookings', 'Workspace', Icons.dashboard_rounded),
    _DashboardTab('listings', 'Properties', Icons.business_outlined),
    _DashboardTab('add_property', 'Add Property', Icons.add_circle_outline),
    _DashboardTab('favorites', 'Favorites', Icons.favorite_outline),
    _DashboardTab('transactions', 'Transactions', Icons.credit_card_outlined),
    _DashboardTab('subscriptions', 'Subscription', Icons.workspace_premium_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final bookingState = context.watch<BookingBloc>().state;
    final myBookings = bookingState.bookings;
    final myProperties = context.watch<CatalogBloc>().state.properties.where((p) => p.ownerId == user?.id).toList();
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(user),
              16.verticalSpace,
              _buildMetricsRow(myBookings, myProperties),
              16.verticalSpace,
              _buildTabBar(),
              16.verticalSpace,
              _buildTabContent(myBookings, myProperties),
            ],
          ),
        ),
        if (_invoiceBooking != null) _buildInvoiceModal(),
      ],
    );
  }

  Widget _buildHeader(UserProfile? user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20.w,
          backgroundColor: AppColors.primary,
          child: Text(
            (user?.name ?? 'U').characters.first.toUpperCase(),
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back,', style: AppTextStyles.caption),
              Text(user?.name ?? 'User', style: AppTextStyles.subtitle),
            ],
          ),
        ),
        Text(user?.email ?? '', style: AppTextStyles.small, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _buildMetricsRow(List<Booking> myBookings, List<Property> myProperties) {
    final activeBookingsCount = myBookings.where((b) => b.status == BookingStatus.accepted || b.status == BookingStatus.pending).length;
    final totalInvestmentSum = myBookings.where((b) => b.paymentStatus == PaymentStatus.paid && b.status != BookingStatus.cancelled)
        .fold(0.0, (s, b) => s + b.totalAmount);

    return Row(
      children: [
        _MetricCard(
          icon: Icons.calendar_month_rounded,
          label: 'Active',
          value: '$activeBookingsCount',
          color: AppColors.primary,
        ),
        SizedBox(width: 12.w),
        _MetricCard(
          icon: Icons.account_balance_wallet_rounded,
          label: 'Invested',
          value: '₹${totalInvestmentSum.toInt()}',
          color: AppColors.success,
        ),
        SizedBox(width: 12.w),
        _MetricCard(
          icon: Icons.business_rounded,
          label: 'Listings',
          value: '${myProperties.length}',
          color: AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final tab = _tabs[index];
          final isSelected = _activeTab == tab.key;
          return GestureDetector(
            onTap: () => setState(() => _activeTab = tab.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected ? Colors.transparent : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(tab.icon, size: 16.w, color: isSelected ? Colors.white : AppColors.textTertiary),
                  SizedBox(width: 6.w),
                  Text(
                    tab.label,
                    style: AppTextStyles.small.copyWith(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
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

  // ──── 1. WORKSPACE TAB ────
  Widget _buildBookingsTab(List<Booking> myBookings) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Workspace Bookings', style: AppTextStyles.h3),
                    SizedBox(height: 2.h),
                    Text('Your active and past reservations',
                        style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text('${myBookings.length} total',
                      style: AppTextStyles.mono.copyWith(fontSize: 10.sp, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            if (myBookings.isEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(40.w),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64.w, height: 64.w,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.dashboard_customize_outlined, size: 32.w, color: AppColors.primary),
                    ),
                    SizedBox(height: 16.h),
                    Text('No Workspace Reservations', style: AppTextStyles.h3),
                    SizedBox(height: 4.h),
                    Text(
                      "You haven't reserved any desks or cabins yet.\nBrowse our catalog to find your perfect space.",
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...myBookings.map((b) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildBookingCard(b),
              )),
          ],
        );
      },
    );
  }

  Widget _buildBookingCard(Booking b) {
    final statusColor = b.status == BookingStatus.accepted
        ? AppColors.success
        : b.status == BookingStatus.pending
            ? AppColors.warning
            : AppColors.error;

    final statusLabel = b.status == BookingStatus.accepted
        ? 'Confirmed'
        : b.status == BookingStatus.pending
            ? 'Pending'
            : b.status == BookingStatus.cancelled
                ? 'Cancelled'
                : 'Rejected';

    return Container(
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
          // Top section with status
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 14.w, 16.w, 12.w),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(b.id, style: AppTextStyles.mono.copyWith(color: AppColors.primary, fontSize: 9.sp, fontWeight: FontWeight.bold)),
                ),
                SizedBox(width: 8.w),
                Text('·  ${b.bookingDate}', style: AppTextStyles.small.copyWith(color: AppColors.textTertiary, fontSize: 10.sp)),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.w, height: 6.w,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        statusLabel,
                        style: AppTextStyles.captionBold.copyWith(color: statusColor, fontSize: 10.sp),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.propertyName, style: AppTextStyles.bodyMedium.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600)),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14.w, color: AppColors.textTertiary),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(b.propertyAddress, style: AppTextStyles.small, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isRow = constraints.maxWidth > 360;
                      if (isRow) {
                        return Row(
                          children: [
                            _buildInfoChip(Icons.calendar_month_rounded, b.date),
                            SizedBox(width: 20.w),
                            _buildInfoChip(Icons.access_time_rounded, b.timeSlot),
                            const Spacer(),
                            _buildInfoChip(Icons.timer_outlined, b.duration),
                          ],
                        );
                      }
                      return Wrap(
                        spacing: 12.w,
                        runSpacing: 8.h,
                        children: [
                          _buildInfoChip(Icons.calendar_month_rounded, b.date),
                          _buildInfoChip(Icons.access_time_rounded, b.timeSlot),
                          _buildInfoChip(Icons.timer_outlined, b.duration),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 16.h),
                Divider(height: 1, color: AppColors.divider),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Amount', style: AppTextStyles.caption.copyWith(fontSize: 10.sp, color: AppColors.textTertiary)),
                        SizedBox(height: 2.h),
                        Text(
                          '₹${b.totalAmount.toInt()}',
                          style: AppTextStyles.priceSmall,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _buildActionButton(
                          icon: Icons.receipt_long_outlined,
                          onTap: () => setState(() => _invoiceBooking = b),
                        ),
                        if (b.status != BookingStatus.cancelled && b.status != BookingStatus.rejected) ...[
                          SizedBox(width: 8.w),
                          _buildActionChip(
                            label: 'Reschedule',
                            color: AppColors.primary,
                            onTap: () => RescheduleBottomSheet.show(context, b),
                          ),
                          SizedBox(width: 8.w),
                          _buildActionChip(
                            label: 'Cancel',
                            color: AppColors.error,
                            onTap: () => CancelBookingDialog.show(context, b),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.w, color: AppColors.primary),
        SizedBox(width: 6.w),
        Text(text, style: AppTextStyles.small),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 16.w, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildActionChip({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Text(label,
            style: AppTextStyles.small.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 11.sp,
            )),
      ),
    );
  }

  // ──── 2. PROPERTIES TAB ────
  Widget _buildListingsTab(List<Property> myProperties) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Properties', style: AppTextStyles.h3),
                      SizedBox(height: 2.h),
                      Text('Manage your listed spaces',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                ),
                SizedBox(
                  height: 36.h,
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _activeTab = 'add_property'),
                    icon: Icon(Icons.add, size: 16.w),
                    label: Text('Add New', style: AppTextStyles.buttonSmall),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            if (myProperties.isEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(40.w),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64.w, height: 64.w,
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.business_outlined, size: 32.w, color: AppColors.warning),
                    ),
                    SizedBox(height: 16.h),
                    Text('No Properties Listed', style: AppTextStyles.h3),
                    SizedBox(height: 4.h),
                    Text('Add your first property to start listing.',
                        style: AppTextStyles.caption, textAlign: TextAlign.center),
                  ],
                ),
              )
            else
              ...myProperties.map((p) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildListingCard(p),
              )),
          ],
        );
      },
    );
  }

  Widget _buildListingCard(Property p) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 14.w, 16.w, 12.w),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: p.isVerified
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.w, height: 6.w,
                        decoration: BoxDecoration(
                          color: p.isVerified ? AppColors.success : AppColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        p.isVerified ? 'Published' : 'Pending Review',
                        style: AppTextStyles.captionBold.copyWith(
                          color: p.isVerified ? AppColors.success : AppColors.warning,
                          fontSize: 10.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                if (p.isBooked) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE11D48).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6.w, height: 6.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE11D48),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'Booked',
                          style: AppTextStyles.captionBold.copyWith(
                            color: const Color(0xFFE11D48),
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    showDialog(context: context, builder: (_) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                      title: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20.w),
                          SizedBox(width: 8.w),
                          Text('Delete Listing', style: AppTextStyles.h4),
                        ],
                      ),
                      content: Text(
                          'Permanently remove "${p.name}" from your listings?',
                          style: AppTextStyles.body),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancel', style: AppTextStyles.body)),
                        TextButton(
                            onPressed: () {
                              context.read<CatalogBloc>().add(
                                  CatalogDeleteProperty(propertyId: p.id));
                              Navigator.pop(context);
                            },
                            child: Text('Delete',
                                style: AppTextStyles.body.copyWith(color: AppColors.error))),
                      ],
                    ));
                  },
                  child: Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(Icons.delete_outline, size: 16.w, color: AppColors.textTertiary),
                  ),
                ),
              ],
            ),
          ),
          // Image
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
            child: AspectRatio(
              aspectRatio: 2.8,
              child: CachedNetworkImage(
                imageUrl: p.image, width: double.infinity, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.background,
                  child: Icon(Icons.business, color: AppColors.textTertiary, size: 32.w),
                ),
              ),
            ),
          ),
          // Body
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                    style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 15.sp, fontWeight: FontWeight.w600)),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14.w, color: AppColors.textTertiary),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text('${p.area}, ${p.city}',
                          style: AppTextStyles.small, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isRow = constraints.maxWidth > 300;
                      if (isRow) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Valuation',
                                    style: AppTextStyles.caption.copyWith(
                                        fontSize: 10.sp, color: AppColors.textTertiary)),
                                SizedBox(height: 2.h),
                                Text('₹${p.price.toInt()}', style: AppTextStyles.priceSmall),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Category',
                                    style: AppTextStyles.caption.copyWith(
                                        fontSize: 10.sp, color: AppColors.textTertiary)),
                                SizedBox(height: 2.h),
                                Text(p.subtype,
                                    style: AppTextStyles.small.copyWith(
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        );
                      }
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Valuation',
                                  style: AppTextStyles.caption.copyWith(
                                      fontSize: 10.sp, color: AppColors.textTertiary)),
                              Text('₹${p.price.toInt()}', style: AppTextStyles.priceSmall),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Category',
                                  style: AppTextStyles.caption.copyWith(
                                      fontSize: 10.sp, color: AppColors.textTertiary)),
                              Text(p.subtype,
                                  style: AppTextStyles.small.copyWith(
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => PropertyDetailsPage(property: p))),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text('View Details', style: AppTextStyles.buttonSmall),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──── 3. ADD PROPERTY TAB ────
  Widget _buildAddPropertyTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('List a Property', style: AppTextStyles.subtitle),
        SizedBox(height: 8.h),
        Text('Fill in the details to list your property for sale or lease.', style: AppTextStyles.caption),
        SizedBox(height: 16.h),
        if (_formSubmitted)
          _buildFormSuccess()
        else
          _buildAddPropertyForm(),
      ],
    );
  }

  Widget _buildFormSuccess() {
    return Container(
      padding: EdgeInsets.all(32.w),
      child: Column(
        children: [
          Container(
            width: 48.w, height: 48.w,
            decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, color: AppColors.success, size: 24.w),
          ),
          16.verticalSpace,
          Text('Listing Submitted!', style: AppTextStyles.subtitle),
          8.verticalSpace,
          Text('Our team will review and publish your listing shortly.', style: AppTextStyles.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildAddPropertyForm() {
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
          Text('Property / Office Complex Name', style: AppTextStyles.bodyMedium),
          SizedBox(height: 6.h),
          _buildFormTextField(
            hint: 'e.g. VSP Cyber Heights Workspace',
            onChanged: (v) => _formTitle = v,
          ),
          SizedBox(height: 14.h),

          Text('Offer Category Type', style: AppTextStyles.bodyMedium),
          SizedBox(height: 6.h),
          _buildCategorySelector(),
          SizedBox(height: 14.h),

          Text('Target Country', style: AppTextStyles.bodyMedium),
          SizedBox(height: 6.h),
          _buildCountryToggle(),
          SizedBox(height: 14.h),

          Text('Sub-Category Variant', style: AppTextStyles.bodyMedium),
          SizedBox(height: 6.h),
          _buildSubtypeSelector(),
          SizedBox(height: 14.h),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_formCountry == 'USA' ? 'State / Region' : 'City / Metro Hub', style: AppTextStyles.bodyMedium),
                    SizedBox(height: 6.h),
                    _buildStateSelector(),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_formCountry == 'USA' ? 'City' : 'Neighborhood Area', style: AppTextStyles.bodyMedium),
                    SizedBox(height: 6.h),
                    _buildCitySelector(),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price (${_formCountry == 'USA' ? '\$' : '₹'})', style: AppTextStyles.bodyMedium),
                    SizedBox(height: 6.h),
                    _buildFormTextField(
                      hint: _formCountry == 'USA' ? 'e.g. 12000' : 'e.g. 500',
                      keyboardType: TextInputType.number,
                      onChanged: (v) => _formPrice = double.tryParse(v) ?? 500,
                    ),
                  ],
                ),
              ),
              if (_formCategory == 'coworking' || _formSubtype == 'Office Spaces') ...[
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Seating Capacity', style: AppTextStyles.bodyMedium),
                      SizedBox(height: 6.h),
                      _buildFormTextField(
                        hint: 'e.g. 10',
                        keyboardType: TextInputType.number,
                        onChanged: (v) => _formCapacity = int.tryParse(v) ?? 10,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 14.h),

          Text('Complete Address', style: AppTextStyles.bodyMedium),
          SizedBox(height: 6.h),
          _buildFormTextField(
            hint: 'e.g. Plot 42, Phase II, HITEC City',
            onChanged: (v) => _formAddress = v,
          ),
          SizedBox(height: 14.h),

          Text('Description & Specifications', style: AppTextStyles.bodyMedium),
          SizedBox(height: 6.h),
          _buildFormTextField(
            hint: 'Highlight materials, connectivity, power setups...',
            maxLines: 3,
            onChanged: (v) => _formDescription = v,
          ),
          SizedBox(height: 14.h),

          Row(
            children: [
              Expanded(child: _buildMediaUploadBox()),
              SizedBox(width: 12.w),
              Expanded(child: _buildDocumentUploadBox()),
            ],
          ),
          SizedBox(height: 14.h),

          Text('Amenities Included', style: AppTextStyles.bodyMedium),
          SizedBox(height: 8.h),
          _buildAmenitiesGrid(),
          SizedBox(height: 20.h),

          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton(
              onPressed: _submitProperty,
              child: Text('Submit Listing for Verification', style: AppTextStyles.button),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormTextField({
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.small.copyWith(color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: maxLines > 1 ? 12.h : 12.h),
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
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
    );
  }

  Widget _buildCategorySelector() {
    final categories = [
      {'value': 'coworking', 'label': 'Coworking Space'},
      {'value': 'buy_residential', 'label': 'Buy Residential'},
      {'value': 'buy_commercial', 'label': 'Buy Commercial'},
      {'value': 'rent_commercial', 'label': 'Rent Commercial'},
    ];
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: categories.map((cat) {
          final isSelected = _formCategory == cat['value'];
          return Expanded(
            child: GestureDetector(
              onTap: () => _syncFormSubtypeDefault(cat['value']!),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  cat['label']!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.small.copyWith(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _syncFormSubtypeDefault(String categoryValue) {
    setState(() {
      _formCategory = categoryValue;
      if (categoryValue == 'buy_residential') {
        _formSubtype = 'Apartment';
        _formPrice = 8500000;
      } else if (categoryValue == 'buy_commercial') {
        _formSubtype = 'Office Space';
        _formPrice = 22000000;
      } else if (categoryValue == 'rent_commercial') {
        _formSubtype = 'Office Spaces';
        _formPrice = 45000;
      } else {
        _formSubtype = 'Hot Desk';
        _formPrice = 500;
      }
    });
  }

  Widget _buildCountryToggle() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _handleFormCountryChoice('India'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(vertical: 12.h),
              decoration: BoxDecoration(
                color: _formCountry == 'India' ? AppColors.primary : AppColors.background,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: _formCountry == 'India' ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                'India',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: _formCountry == 'India' ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: GestureDetector(
            onTap: () => _handleFormCountryChoice('USA'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(vertical: 12.h),
              decoration: BoxDecoration(
                color: _formCountry == 'USA' ? AppColors.primary : AppColors.background,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: _formCountry == 'USA' ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                'USA',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: _formCountry == 'USA' ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleFormCountryChoice(String country) {
    setState(() {
      _formCountry = country;
      if (country == 'USA') {
        _formState = 'Texas';
        _formCity = 'Houston';
        _formArea = 'Downtown';
      } else {
        _formState = 'Hyderabad';
        _formCity = 'Hyderabad';
        _formArea = 'Gachibowli';
      }
    });
  }

  Widget _buildSubtypeSelector() {
    Map<String, List<String>> subtypes = {
      'coworking': ['Hot Desk', 'Dedicated Desk', 'Private Cabin', 'Meeting Room', 'Conference Room', 'Event Space'],
      'buy_residential': ['Apartment', 'Villa', 'Independent House', 'Plot'],
      'buy_commercial': ['Office Space', 'Commercial Building', 'Retail Shop', 'Warehouse', 'Business Center', 'Commercial Plot'],
      'rent_commercial': ['Office Spaces', 'Coworking Spaces', 'Meeting Rooms', 'Conference Rooms', 'Commercial Buildings', 'Retail Spaces', 'Warehouses', 'Business Centers'],
    };
    final options = subtypes[_formCategory] ?? ['Hot Desk'];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _formSubtype,
          isExpanded: true,
          dropdownColor: AppColors.card,
          items: options.map((s) => DropdownMenuItem(
            value: s,
            child: Text(s, style: AppTextStyles.body),
          )).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _formSubtype = v);
          },
        ),
      ),
    );
  }

  Widget _buildStateSelector() {
    final states = LocationUtils.getStates(_formCountry);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: states.contains(_formState) ? _formState : states.firstOrNull ?? _formState,
          isExpanded: true,
          dropdownColor: AppColors.card,
          items: states.map((s) => DropdownMenuItem(
            value: s,
            child: Text(s, style: AppTextStyles.body),
          )).toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() {
                _formState = v;
                final cities = LocationUtils.getCities(_formCountry, v);
                _formCity = cities.isNotEmpty ? cities.first : v;
                _formArea = cities.isNotEmpty ? cities.first : '';
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildCitySelector() {
    final cities = LocationUtils.getCities(_formCountry, _formState);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: cities.contains(_formCity) ? _formCity : (cities.isNotEmpty ? cities.first : _formCity),
          isExpanded: true,
          dropdownColor: AppColors.card,
          items: cities.map((c) => DropdownMenuItem(
            value: c,
            child: Text(c, style: AppTextStyles.body),
          )).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _formCity = v);
          },
        ),
      ),
    );
  }

  Widget _buildMediaUploadBox() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(Icons.image_outlined, size: 24.w, color: AppColors.primary),
          SizedBox(height: 6.h),
          Text('Photos & Videos', style: AppTextStyles.small.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 6.h),
          if (_formMediaUploaded)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 14.w, color: AppColors.success),
                SizedBox(width: 4.w),
                Text('Uploaded', style: AppTextStyles.small.copyWith(color: AppColors.success)),
              ],
            )
          else
            GestureDetector(
              onTap: () {
                setState(() {
                  _formMediaUploaded = true;
                  _formImage = 'https://images.unsplash.com/photo-1554469384-e58fac16e23a?auto=format&fit=crop&w=800&q=80';
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text('Upload', style: AppTextStyles.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDocumentUploadBox() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(Icons.description_outlined, size: 24.w, color: AppColors.primary),
          SizedBox(height: 6.h),
          Text('Legal Documents', style: AppTextStyles.small.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 6.h),
          if (_formDocUploaded)
            Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 14.w, color: AppColors.success),
                    SizedBox(width: 4.w),
                    Text('Uploaded', style: AppTextStyles.small.copyWith(color: AppColors.success)),
                  ],
                ),
                Text(_formDocName, style: AppTextStyles.mono.copyWith(fontSize: 8.sp, color: AppColors.textTertiary)),
              ],
            )
          else
            GestureDetector(
              onTap: () {
                setState(() {
                  _formDocUploaded = true;
                  _formDocName = 'VSP_OWNERSHIP_AUDIT_VERIFICATION.pdf';
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text('Upload PDF', style: AppTextStyles.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesGrid() {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: _amenitiesList.map((am) {
        final selected = _formAmenities.contains(am);
        return GestureDetector(
          onTap: () => _handleFormToggleAmenity(am),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.background,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                  size: 14.w,
                  color: selected ? AppColors.primary : AppColors.textHint,
                ),
                SizedBox(width: 6.w),
                Text(am, style: AppTextStyles.small.copyWith(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                )),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _handleFormToggleAmenity(String amenity) {
    setState(() {
      if (_formAmenities.contains(amenity)) {
        _formAmenities.remove(amenity);
      } else {
        _formAmenities.add(amenity);
      }
    });
  }

  void _submitProperty() {
    if (_formTitle.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in the property name.')));
      return;
    }
    final user = context.read<AuthBloc>().state.user;
    final newProperty = Property(
      id: 'user-prop-${DateTime.now().millisecondsSinceEpoch}',
      name: _formTitle.trim(),
      address: _formAddress.trim(),
      country: _formCountry, state: _formState, city: _formCity, area: _formArea,
      category: PropertyCategory.fromValue(_formCategory),
      subtype: _formSubtype, price: _formPrice, seatingCapacity: _formCapacity,
      image: _formImage, images: [_formImage],
      description: _formDescription.trim(),
      amenities: List.from(_formAmenities), isVerified: false,
      ownerName: user?.name ?? '', ownerEmail: user?.email ?? '',
      ownerPhone: user?.phone ?? '', ownerId: user?.id ?? '',
      createdAt: DateTime.now().toIso8601String().split('T')[0],
      documentUrl: _formDocUploaded ? _formDocName : null,
      rating: 5.0, reviewsCount: 0,
    );
    setState(() => _formSubmitted = true);
    context.read<CatalogBloc>().add(CatalogAddProperty(property: newProperty));
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _formSubmitted = false;
          _formTitle = ''; _formAddress = ''; _formDescription = '';
          _formCountry = 'India';
          _formState = 'Hyderabad';
          _formCity = 'Hyderabad';
          _formArea = 'Gachibowli';
          _formCategory = 'coworking';
          _formSubtype = 'Hot Desk';
          _formPrice = 500;
          _formCapacity = 10;
          _formAmenities = ['WiFi', 'Air Conditioning'];
          _formDocUploaded = false;
          _formMediaUploaded = false;
          _formDocName = 'VSP_OWNERSHIP_PROOF.pdf';
          _activeTab = 'listings';
        });
      }
    });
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
            Text('Saved Favorites', style: AppTextStyles.subtitle),
            SizedBox(height: 12.h),
            if (favProperties.isEmpty)
              _buildEmptyState('No favorites yet', 'Save properties you love')
            else
              ...favProperties.map((p) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildFavCard(p),
              )),
          ],
        );
      },
    );
  }

  Widget _buildFavCard(Property p) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: CachedNetworkImage(
              imageUrl: p.image, width: 64.w, height: 64.w, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                color: AppColors.divider, width: 64.w, height: 64.w,
                child: Icon(Icons.business, color: AppColors.textHint),
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${p.city}, ${p.country}', style: AppTextStyles.caption),
                4.verticalSpace,
                Text('₹${p.price.toInt()}', style: AppTextStyles.priceSmall),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              context.read<CatalogBloc>().add(CatalogToggleFavorite(userId: 'user1', propertyId: p.id));
            },
            child: Icon(Icons.favorite_rounded, color: AppColors.accent, size: 20.w),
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
        Text('Transaction History', style: AppTextStyles.subtitle),
        SizedBox(height: 12.h),
        if (myBookings.isEmpty)
          _buildEmptyState('No transactions', 'Your payment history will appear here')
        else
          ...myBookings.map((b) => Container(
            padding: EdgeInsets.all(14.w),
            margin: EdgeInsets.only(bottom: 8.h),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.id, style: AppTextStyles.mono.copyWith(color: AppColors.primary)),
                      Text(b.propertyName, style: AppTextStyles.caption),
                      Text(b.bookingDate, style: AppTextStyles.small),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${b.totalAmount.toInt()}', style: AppTextStyles.priceSmall),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: b.paymentStatus == PaymentStatus.paid
                            ? AppColors.success.withValues(alpha: 0.1) : AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        b.paymentStatus.name,
                        style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w600,
                            color: b.paymentStatus == PaymentStatus.paid ? AppColors.success : AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )),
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
        16.verticalSpace,
        Text('Choose Your Plan', style: AppTextStyles.subtitle),
        16.verticalSpace,
        _buildBillingToggle(),
        16.verticalSpace,
        // Plan cards - simplified
        _buildPlanCard(
          name: 'Basic',
          price: '₹0',
          period: 'Free',
          features: ['Standard desk bookings', 'Property listings (1)'],
          isCurrent: (user?.subscriptionPlan?.name ?? 'free') == 'free',
          isPopular: false,
        ),
        SizedBox(height: 12.h),
        _buildPlanCard(
          name: 'Executive',
          price: _billingCycle == _BillingCycle.yearly ? '₹1,999' : '₹2,499',
          period: '/mo',
          features: ['10% off on desks', 'Unlimited listings', 'Priority verification'],
          isCurrent: user?.subscriptionPlan?.name == 'executivePass',
          isPopular: true,
        ),
        SizedBox(height: 12.h),
        _buildPlanCard(
          name: 'Corporate VIP',
          price: _billingCycle == _BillingCycle.yearly ? '₹6,399' : '₹7,999',
          period: '/mo',
          features: ['20% off all spaces', 'VIP badge', 'Dedicated support'],
          isCurrent: user?.subscriptionPlan?.name == 'corporateVIP',
          isPopular: false,
        ),
        if (_checkoutPlan != null) _buildCheckoutSection(),
      ],
    );
  }

  Widget _buildBillingToggle() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _billingCycle = _BillingCycle.monthly),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                decoration: BoxDecoration(
                  color: _billingCycle == _BillingCycle.monthly ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text('Monthly', textAlign: TextAlign.center,
                    style: AppTextStyles.small.copyWith(fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _billingCycle = _BillingCycle.yearly),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                decoration: BoxDecoration(
                  color: _billingCycle == _BillingCycle.yearly ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Yearly', style: AppTextStyles.small.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(width: 4.w),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text('Save 20%', style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w600, color: AppColors.success)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required String name,
    required String price,
    required String period,
    required List<String> features,
    required bool isCurrent,
    required bool isPopular,
    VoidCallback? onUpgrade,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isPopular ? AppColors.primary : AppColors.border,
          width: isPopular ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(name, style: AppTextStyles.subtitle),
              if (isPopular) ...[
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text('Popular', style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w600, color: AppColors.primary)),
                ),
              ],
            ],
          ),
          8.verticalSpace,
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: AppTextStyles.h2),
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(period, style: AppTextStyles.caption),
              ),
            ],
          ),
          12.verticalSpace,
          ...features.map((f) => Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, size: 14.w, color: AppColors.success),
                SizedBox(width: 8.w),
                Text(f, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          )),
          16.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: isCurrent
                ? OutlinedButton(
                    onPressed: null,
                    child: Text('Current Plan', style: AppTextStyles.bodyMedium),
                  )
                : ElevatedButton(
                    onPressed: () => setState(() { _checkoutPlan = name; _upgradeMessage = ''; }),
                    child: Text('Upgrade', style: AppTextStyles.button),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPlanHeader(UserProfile user) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.w,
            backgroundColor: AppColors.primary,
            child: Text(
              (user.name).characters.first.toUpperCase(),
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
                Text(
                  user.subscriptionPlan != null ? '${user.subscriptionPlan!.name} Plan' : 'Free Plan',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
                ),
              ],
            ),
          ),
          Icon(Icons.workspace_premium_rounded, color: AppColors.warning, size: 24.w),
        ],
      ),
    );
  }

  Widget _buildUpgradeBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppColors.success, size: 20.w),
          SizedBox(width: 8.w),
          Expanded(child: Text(_upgradeMessage, style: AppTextStyles.small.copyWith(color: AppColors.success))),
        ],
      ),
    );
  }

  Widget _buildCheckoutSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(top: 16.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Upgrade to $_checkoutPlan', style: AppTextStyles.subtitle),
          SizedBox(height: 16.h),
          TextField(
            decoration: InputDecoration(
              hintText: 'UPI ID (e.g. name@upi)',
              hintStyle: AppTextStyles.small.copyWith(color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.background,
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
            ),
            onChanged: (v) => _paymentUpiId = v,
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _submittingUpgrade = true;
                  _upgradeMessage = '';
                });
                Future.delayed(const Duration(seconds: 2), () {
                  if (!mounted) return;
                  setState(() {
                    _submittingUpgrade = false;
                    _upgradeMessage = 'Successfully upgraded to $_checkoutPlan!';
                    _checkoutPlan = null;
                  });
                });
              },
              child: _submittingUpgrade
                  ? SizedBox(width: 16.w, height: 16.w, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Pay & Upgrade', style: AppTextStyles.button),
            ),
          ),
        ],
      ),
    );
  }

  // ──── HELPERS ────
  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(32.w),
      child: Column(
        children: [
          Container(
            width: 56.w, height: 56.w,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.inbox_outlined, size: 28.w, color: AppColors.primary),
          ),
          12.verticalSpace,
          Text(title, style: AppTextStyles.subtitle),
          4.verticalSpace,
          Text(subtitle, style: AppTextStyles.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildInvoiceModal() {
    final b = _invoiceBooking!;
    final paymentLabel = b.paymentMethod == PaymentMethod.upi
        ? 'UPI'
        : b.paymentMethod == PaymentMethod.creditCard
            ? 'Credit Card'
            : b.paymentMethod == PaymentMethod.debitCard
                ? 'Debit Card'
                : 'Net Banking';
    final paymentStatusLabel = b.paymentStatus == PaymentStatus.paid
        ? 'Paid'
        : b.paymentStatus == PaymentStatus.refunded
            ? 'Refunded'
            : 'Pending';
    final paymentStatusColor = b.paymentStatus == PaymentStatus.paid
        ? AppColors.success
        : b.paymentStatus == PaymentStatus.refunded
            ? AppColors.warning
            : AppColors.error;
    final partner = context.read<CatalogBloc>().state.properties
        .where((p) => p.id == b.propertyId).firstOrNull;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 32,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: EdgeInsets.fromLTRB(24.w, 24.w, 24.w, 16.w),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: AppColors.border)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('TAX INVOICE',
                                        style: AppTextStyles.h2.copyWith(
                                            color: AppColors.primary, letterSpacing: 2)),
                                    SizedBox(height: 2.h),
                                    Text('VSP CoSpace',
                                        style: AppTextStyles.caption.copyWith(
                                            color: AppColors.textTertiary)),
                                  ],
                                ),
                              ),
                              Container(
                                width: 48.w, height: 48.w,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                  ),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Icon(Icons.receipt_long_rounded,
                                    color: Colors.white, size: 24.w),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: Text('Invoice #${b.id}',
                                    style: AppTextStyles.mono.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary)),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: paymentStatusColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6.w, height: 6.w,
                                      decoration: BoxDecoration(
                                        color: paymentStatusColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(paymentStatusLabel,
                                        style: AppTextStyles.captionBold.copyWith(
                                            color: paymentStatusColor, fontSize: 10.sp)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Body
                    Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Customer details
                          Text('Billed To (Tenant)', style: AppTextStyles.captionBold),
                          SizedBox(height: 6.h),
                          _invoiceRow('Name', b.userName),
                          _invoiceRow('Email', b.userEmail),
                          _invoiceRow('Phone', b.userPhone),
                          SizedBox(height: 16.h),
                          // Property Channel Partner
                          Text('Property Channel Partner',
                              style: AppTextStyles.captionBold),
                          SizedBox(height: 6.h),
                          if (partner != null) ...[
                            _invoiceRow('Operator', partner.ownerName),
                            _invoiceRow('Direct', partner.ownerPhone),
                            _invoiceRow('Facility', '${partner.address}, ${partner.city}'),
                          ] else ...[
                            _invoiceRow('Operator', 'VSP Admin'),
                            _invoiceRow('Direct', '+91 80081 23456'),
                            _invoiceRow('Facility', b.propertyAddress),
                          ],
                          SizedBox(height: 16.h),
                          // Property details
                          Text('Booking Details', style: AppTextStyles.captionBold),
                          SizedBox(height: 6.h),
                          _invoiceRow('Property', b.propertyName),
                          _invoiceRow('Address', b.propertyAddress),
                          _invoiceRow('Date', b.date),
                          _invoiceRow('Time', b.timeSlot),
                          _invoiceRow('Duration', b.duration),
                          SizedBox(height: 20.h),
                          // Pricing breakdown
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                _priceRow('Subtotal', '₹${b.subtotal.toInt()}'),
                                SizedBox(height: 8.h),
                                _priceRow(
                                    'GST (18%)', '₹${b.taxes.toInt()}'),
                                Divider(height: 20, color: AppColors.divider),
                                _priceRow('Total Amount',
                                    '₹${b.totalAmount.toInt()}',
                                    isTotal: true),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),
                          // Payment method
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Payment Method',
                                      style: AppTextStyles.caption.copyWith(
                                          fontSize: 10.sp,
                                          color: AppColors.textTertiary)),
                                  SizedBox(height: 2.h),
                                  Text(paymentLabel,
                                      style: AppTextStyles.small.copyWith(
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('Booking Date',
                                      style: AppTextStyles.caption.copyWith(
                                          fontSize: 10.sp,
                                          color: AppColors.textTertiary)),
                                  SizedBox(height: 2.h),
                                  Text(b.bookingDate,
                                      style: AppTextStyles.small.copyWith(
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                          if (b.qrCodeValue.isNotEmpty) ...[
                            SizedBox(height: 16.h),
                            // QR code area
                            Center(
                              child: Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 80.w, height: 80.w,
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Center(
                                        child: Icon(Icons.qr_code_rounded,
                                            size: 60.w, color: AppColors.textPrimary),
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text('Scan to verify',
                                        style: AppTextStyles.caption.copyWith(
                                            fontSize: 9.sp,
                                            color: AppColors.textTertiary)),
                                    Text(b.qrCodeValue,
                                        style: AppTextStyles.mono.copyWith(
                                            fontSize: 9.sp,
                                            color: AppColors.textTertiary)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: 12.h),
                          Text(
                            'This is a computer-generated receipt and does not require a physical signature.',
                            style: AppTextStyles.caption.copyWith(
                                fontSize: 9.sp, color: AppColors.textTertiary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    // Footer actions
                    Container(
                      padding: EdgeInsets.fromLTRB(24.w, 16.w, 24.w, 24.w),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _invoiceBooking = null),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r)),
                                side: BorderSide(color: AppColors.border),
                              ),
                              child: Text('Close',
                                  style: AppTextStyles.buttonSmall.copyWith(
                                      color: AppColors.textSecondary)),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Invoice PDF downloaded: ${b.id}',
                                        style: AppTextStyles.small.copyWith(
                                            color: Colors.white)),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.r)),
                                  ),
                                );
                                setState(() => _invoiceBooking = null);
                              },
                              icon: Icon(Icons.download_rounded, size: 18.w),
                              label: Text('Download PDF',
                                  style: AppTextStyles.buttonSmall),
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _invoiceRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64.w,
            child: Text(label,
                style: AppTextStyles.small.copyWith(
                    color: AppColors.textTertiary, fontSize: 10.sp)),
          ),
          Expanded(
            child: Text(value,
                style: AppTextStyles.body.copyWith(fontSize: 12.sp),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: (isTotal ? AppTextStyles.bodyMedium : AppTextStyles.body).copyWith(
                fontSize: isTotal ? 13.sp : 12.sp,
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400)),
        Text(amount,
            style: (isTotal ? AppTextStyles.h4 : AppTextStyles.bodyMedium).copyWith(
                fontSize: isTotal ? 15.sp : 12.sp,
                color: isTotal ? AppColors.primary : AppColors.textPrimary)),
      ],
    );
  }
}

class _DashboardTab {
  final String key;
  final String label;
  final IconData icon;
  const _DashboardTab(this.key, this.label, this.icon);
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon, required this.label, required this.value, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36.w, height: 36.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 18.w, color: color),
            ),
            8.verticalSpace,
            Text(value, style: AppTextStyles.h3.copyWith(fontSize: 20.sp)),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
