import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../catalog/domain/entities/property.dart';
import '../../../catalog/presentation/bloc/catalog_bloc.dart';
import '../../../booking/domain/entities/booking.dart';
import '../../../booking/presentation/bloc/booking_bloc.dart';
import '../../../authentication/domain/entities/user_profile.dart';
import '../../../../core/utils/responsive.dart';

// Mock data matching React demo
final _mockBookings = [
  Booking(
    id: 'VSP-BOOK-48291',
    propertyId: 'prop-1',
    propertyName: 'Innov8 Coworking HITEC City',
    propertyImage: '',
    propertyAddress: 'HITEC City, Hyderabad',
    userId: 'usr-1',
    userName: 'Kunal Shah',
    userPhone: '+91 99887 76655',
    userEmail: 'kunal@credstory.com',
    date: 'Jun 15, 2025',
    timeSlot: '09:00 AM - 01:00 PM',
    duration: 'Half Day',
    totalAmount: 7080,
    status: BookingStatus.accepted,
    paymentMethod: PaymentMethod.upi,
    paymentStatus: PaymentStatus.paid,
    bookingDate: 'Jun 10, 2025',
    qrCodeValue: 'QR-VSP-48291',
    subtotal: 6000,
    taxes: 1080,
  ),
  Booking(
    id: 'VSP-BOOK-71562',
    propertyId: 'prop-2',
    propertyName: '91Springboard Koramangala',
    propertyImage: '',
    propertyAddress: 'Koramangala, Bengaluru',
    userId: 'usr-1',
    userName: 'Kunal Shah',
    userPhone: '+91 99887 76655',
    userEmail: 'kunal@credstory.com',
    date: 'Jun 20, 2025',
    timeSlot: 'Full Day',
    duration: 'Full Day',
    totalAmount: 236,
    status: BookingStatus.pending,
    paymentMethod: PaymentMethod.upi,
    paymentStatus: PaymentStatus.pending,
    bookingDate: 'Jun 12, 2025',
    qrCodeValue: 'QR-VSP-71562',
    subtotal: 200,
    taxes: 36,
  ),
];

final _mockUsers = [
  UserProfile(
    id: 'usr-1', firstName: 'Kunal', lastName: 'Shah', name: 'Kunal Shah',
    email: 'kunal@credstory.com', phone: '+91 99887 76655', role: UserRole.user,
    company: 'CRED Story Ltd', avatar: '', country: 'India', city: 'Hyderabad',
    createdAt: '2025-01-15',
  ),
  UserProfile(
    id: 'usr-2', firstName: 'Aditya', lastName: 'Vikram', name: 'Aditya Vikram',
    email: 'aditya@example.com', phone: '+91 98765 43210', role: UserRole.user,
    company: 'TechHub Spaces', avatar: '', country: 'India', city: 'Mumbai',
    createdAt: '2025-02-20',
  ),
  UserProfile(
    id: 'usr-3', firstName: 'Priya', lastName: 'Sharma', name: 'Priya Sharma',
    email: 'priya@innov8.com', phone: '+91 97654 32100', role: UserRole.user,
    company: 'Innov8 Coworking', avatar: '', country: 'India', city: 'Bengaluru',
    createdAt: '2025-03-10',
  ),
  UserProfile(
    id: 'usr-4', firstName: 'Suresh', lastName: 'Reddy', name: 'Suresh Reddy',
    email: 'suresh@cowrkspaces.com', phone: '+91 96543 21098', role: UserRole.user,
    company: 'CoWrk Spaces', avatar: '', country: 'India', city: 'Hyderabad',
    createdAt: '2025-04-01',
  ),
];

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String _activeTab = 'verification';
  String _bannerMsg = '';
  bool _isPending = false;

  List<Property> _pendingProps(List<Property> properties) =>
      properties.where((p) => !p.isVerified).toList();
  int _verifiedCount(List<Property> properties) =>
      properties.where((p) => p.isVerified).length;
  double _totalRevenue(List<Booking> bookings) => bookings
      .where((b) => b.paymentStatus == PaymentStatus.paid &&
          b.status != BookingStatus.rejected &&
          b.status != BookingStatus.cancelled)
      .fold(0, (sum, b) => sum + b.totalAmount);
  int _activeBookings(List<Booking> bookings) => bookings
      .where((b) => b.status == BookingStatus.accepted || b.status == BookingStatus.pending)
      .length;
  int _completedBookings(List<Booking> bookings) => bookings
      .where((b) => b.status == BookingStatus.accepted && _isDateInPast(b.date))
      .length;
  int _cancelledBookings(List<Booking> bookings) => bookings
      .where((b) => b.status == BookingStatus.cancelled)
      .length;

  bool _isDateInPast(String dateStr) {
    try {
      final parsed = DateTime.parse(dateStr);
      return parsed.isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  void _verifyAction(Property p, bool approve) {
    setState(() => _isPending = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _isPending = false;
        final updatedProperty = p.copyWith(isVerified: approve);
        context.read<CatalogBloc>().add(CatalogUpdateProperty(property: updatedProperty));
        _showBanner(approve
            ? 'Property listed has been successfully verified & published!'
            : 'Property proposal rejected.');
      });
    });
  }

  void _showBanner(String msg) {
    setState(() => _bannerMsg = msg);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _bannerMsg = '');
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, catalogState) {
        return BlocBuilder<BookingBloc, BookingState>(
          builder: (context, bookingState) {
            final properties = catalogState.properties;
            final bookings = bookingState.bookings;
            return SingleChildScrollView(
              padding: EdgeInsets.all(Responsive.padding(context).w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_bannerMsg.isNotEmpty)
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: Responsive.spacingM.h),
                      padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context).w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F2),
                        border: Border.all(color: const Color(0xFFFECDD3)),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.shield_outlined, size: 15.w, color: const Color(0xFF9F1239)),
                          8.horizontalSpace,
                          Expanded(
                            child: Text(
                              _bannerMsg,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF9F1239),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  _buildKpiRow(properties, bookings),
                  20.verticalSpace,
                  _buildTabBar(properties, bookings),
                  16.verticalSpace,
                  if (_activeTab == 'verification') _buildVerificationTab(properties),
                  if (_activeTab == 'bookings') _buildBookingsTab(bookings),
                  if (_activeTab == 'users') _buildUsersTab(),
                  if (_activeTab == 'reports') _buildReportsTab(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildKpiRow(List<Property> properties, List<Booking> bookings) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 500;
        final pendingProps = _pendingProps(properties);
        final verifiedCount = _verifiedCount(properties);
        return Wrap(
          spacing: Responsive.wrapSpacing(context).w,
          runSpacing: Responsive.wrapRunSpacing(context).h,
          children: [
            _KpiCardDark(
              label: 'Gross System Volume',
              value: '₹${_totalRevenue(bookings).toInt()}',
              icon: Icons.trending_up_rounded,
              iconColor: const Color(0xFF34D399),
              bgColor: const Color(0xFF0F172A),
              width: isWide ? null : double.infinity,
            ),
            _KpiCard(
              label: 'Lease Registry Verified',
              value: '$verifiedCount / ${properties.length} Assets',
              icon: Icons.business_rounded,
              iconColor: const Color(0xFF334155),
              width: isWide ? null : double.infinity,
            ),
            _KpiCard(
              label: 'Verification Queue',
              value: '${pendingProps.length} Pending',
              icon: Icons.verified_user_rounded,
              iconColor: pendingProps.isNotEmpty
                  ? const Color(0xFFD97706)
                  : const Color(0xFF64748B),
              valueColor: pendingProps.isNotEmpty
                  ? const Color(0xFFD97706)
                  : const Color(0xFF64748B),
              width: isWide ? null : double.infinity,
            ),
            _KpiCard(
              label: 'Leads Registered',
              value: '${_mockUsers.length} Ecosystem users',
              icon: Icons.people_outline_rounded,
              iconColor: const Color(0xFF334155),
              width: isWide ? null : double.infinity,
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabBar(List<Property> properties, List<Booking> bookings) {
    final tabs = [
      ('verification', 'Property Verifications', _pendingProps(properties).length),
      ('bookings', 'Monitor Bookings', bookings.length),
      ('users', 'Manage Pool Users', _mockUsers.length),
      ('reports', 'Reports & Analytics', null),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((t) {
          final isSelected = _activeTab == t.$1;
          return GestureDetector(
            onTap: () => setState(() => _activeTab = t.$1),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              margin: EdgeInsets.only(right: 6.w),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE11D48) : Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: isSelected ? null : Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t.$2,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                  if (t.$3 != null) ...[
                    6.horizontalSpace,
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF881337)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(50.r),
                      ),
                      child: Text(
                        '${t.$3}',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: isSelected ? Colors.white : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ──────────── VERIFICATION TAB ────────────
  Widget _buildVerificationTab(List<Property> properties) {
    final pendingProps = _pendingProps(properties);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(bottom: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Listings Awaiting Legal Verification',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                'Inspect occupancy licenses, official deeds, and fire safety certs before public launch.',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
        if (pendingProps.isEmpty)
          Container(
            width: double.infinity,
            constraints: BoxConstraints(maxWidth: 320.w),
            padding: EdgeInsets.all(32.w),
            margin: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              '✨ Verification queue is cleared! All commercial properties are online.',
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),
          )
        else
          Wrap(
            spacing: 20.w,
            runSpacing: 20.h,
            children: pendingProps.map((p) => _buildVerificationCard(p)).toList(),
          ),
      ],
    );
  }

  Widget _buildVerificationCard(Property p) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth > 400 ? null : double.infinity;
        return Container(
          width: cardWidth,
          constraints: BoxConstraints(maxWidth: 400.w),
          padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: const Color(0xFFF1F5F9),
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                  imageUrl: p.image,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(Icons.business, color: const Color(0xFF94A3B8)),
                ),
              ),
              16.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    2.verticalSpace,
                    Text(
                      '${p.address}, ${p.city}',
                      style: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8)),
                    ),
                    4.verticalSpace,
                    Text(
                      'Contact: ${p.ownerName} (${p.ownerPhone})',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          16.verticalSpace,
          Container(
            width: double.infinity,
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
                  'Submitted Legal Documents',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF64748B),
                    letterSpacing: 1,
                  ),
                ),
                8.verticalSpace,
                Row(
                  children: [
                    _DocTile(emoji: '📜', label: 'Deed.pdf'),
                    8.horizontalSpace,
                    _DocTile(emoji: '🪪', label: 'License.pdf'),
                    8.horizontalSpace,
                    _DocTile(emoji: '🔥', label: 'NOC-FIRE.pdf'),
                  ],
                ),
              ],
            ),
          ),
          16.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 32.h,
                child: OutlinedButton(
                  onPressed: _isPending ? null : () => _verifyAction(p, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE11D48),
                    side: const BorderSide(color: Color(0xFFFECDD3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                  ),
                  child: Text(
                    'Reject Listing',
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              10.horizontalSpace,
              SizedBox(
                height: 32.h,
                child: ElevatedButton.icon(
                  onPressed: _isPending ? null : () => _verifyAction(p, true),
                  icon: _isPending
                      ? SizedBox(width: 13.w, height: 13.w, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(Icons.check_rounded, size: 13.w),
                  label: Text(
                    'Approve Documents',
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
        );
      },
    );
  }

  // ──────────── BOOKINGS TAB ────────────
  Widget _buildBookingsTab(List<Booking> bookings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Global Bookings ledger & Compliance',
                    style: TextStyle(
                      fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Track structural parameters of active, completed, or cancelled tenant agreements.',
                    style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            16.horizontalSpace,
            Text(
              '● ${_activeBookings(bookings)} Active  • ${_completedBookings(bookings)} Completed  • ${_cancelledBookings(bookings)} Cancelled',
              style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8), fontFamily: 'monospace'),
            ),
          ],
        ),
        16.verticalSpace,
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
              dataRowMaxHeight: 64.h,
              columnSpacing: 24.w,
              horizontalMargin: 16.w,
              border: TableBorder(
                horizontalInside: BorderSide(color: const Color(0xFFF1F5F9), width: 0.5),
              ),
              columns: [
                DataColumn(label: Text('Booking ID', style: _thStyle())),
                DataColumn(label: Text('Property Space', style: _thStyle())),
                DataColumn(label: Text('Tenant Info', style: _thStyle())),
                DataColumn(label: Text('Target Date / Period', style: _thStyle())),
                DataColumn(label: Text('Contract Value', style: _thStyle())),
                DataColumn(label: Text('Approval Status', style: _thStyle()), numeric: true),
              ],
              rows: bookings.map((b) {
                return DataRow(
                  color: WidgetStateProperty.resolveWith((_) => Colors.transparent),
                  cells: [
                    DataCell(Text(b.id, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A), fontFamily: 'monospace'))),
                    DataCell(Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(b.propertyName, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B))),
                        Text(b.propertyAddress, style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8))),
                      ],
                    )),
                    DataCell(Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(b.userName, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: const Color(0xFF1E293B))),
                        Text(b.userPhone, style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8))),
                      ],
                    )),
                    DataCell(Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(b.date, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: const Color(0xFF1E293B))),
                        Text('${b.timeSlot} (${b.duration})', style: TextStyle(fontSize: 10.sp, color: const Color(0xFF94A3B8))),
                      ],
                    )),
                    DataCell(Text(
                      '₹${b.totalAmount.toInt()}',
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A), fontFamily: 'monospace'),
                    )),
                    DataCell(_buildStatusBadge(b.status)),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // ──────────── USERS TAB ────────────
  Widget _buildUsersTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(bottom: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Registry of Ecosystem Participants',
                style: TextStyle(
                  fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                'Review commercial owners, agency brokers, and enterprise tenants.',
                style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B)),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 16.w,
          runSpacing: 16.h,
          children: _mockUsers.map((u) => _buildUserCard(u)).toList(),
        ),
      ],
    );
  }

  Widget _buildUserCard(UserProfile u) {
    return Container(
      width: 280.w,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFECDD3)),
                ),
                child: Center(
                  child: Text(
                    u.name[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE11D48),
                    ),
                  ),
                ),
              ),
              12.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    u.name,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                    child: Text(
                      u.role.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFBE123C),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          12.verticalSpace,
          Text('Email: ${u.email}', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF475569))),
          2.verticalSpace,
          Text('Phone: ${u.phone}', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF475569))),
          if (u.company != null) ...[
            2.verticalSpace,
            Text('Business: ${u.company}', style: TextStyle(fontSize: 11.sp, color: const Color(0xFF475569))),
          ],
          12.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 28.h,
                child: OutlinedButton(
                  onPressed: () => _showBanner('User account ${u.name} suspended from database.'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE11D48),
                    side: const BorderSide(color: Color(0xFFFECDD3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text('Suspend Access', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600)),
                ),
              ),
              6.horizontalSpace,
              SizedBox(
                height: 28.h,
                child: ElevatedButton(
                  onPressed: () => _showBanner('User account ${u.name} marked as VIP verify role.'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFECFDF5),
                    foregroundColor: const Color(0xFF047857),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    visualDensity: VisualDensity.compact,
                    elevation: 0,
                  ),
                  child: Text('VIP Certify', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ──────────── REPORTS TAB ────────────
  Widget _buildReportsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(bottom: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enterprise Reports & Analytics Engine',
                style: TextStyle(
                  fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                'Live platform performance ratios, occupancy indices, and asset yields.',
                style: TextStyle(fontSize: 11.sp, color: const Color(0xFF64748B)),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 24.w,
          runSpacing: 24.h,
          children: [
            _buildBarChartCard(),
            _buildOccupancyCard(),
          ],
        ),
      ],
    );
  }

  Widget _buildBarChartCard() {
    final segments = [
      ('Coworking Spaces', 0.85, '₹4.5L generated', const Color(0xFF4F46E5)),
      ('Meeting Rooms', 0.65, '₹1.8L generated', const Color(0xFFF59E0B)),
      ('Conference Halls', 0.40, '₹1.0L generated', const Color(0xFF10B981)),
      ('Rent Commercial Office', 0.30, '₹3.5L generated', const Color(0xFFEF4444)),
    ];

    return Container(
      constraints: BoxConstraints(maxWidth: 380.w),
      width: 1.sw < 400.w ? double.infinity : null,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Property Segment Demand Volume',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF334155),
              letterSpacing: 1,
            ),
          ),
          16.verticalSpace,
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: segments.map((s) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.$1,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          Text(
                            '${s.$3} (${(s.$2 * 100).toInt()}%)',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: const Color(0xFF64748B),
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      6.verticalSpace,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(50.r),
                        child: LinearProgressIndicator(
                          value: s.$2,
                          minHeight: 10.h,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation(s.$4),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOccupancyCard() {
    return Container(
      constraints: BoxConstraints(maxWidth: 380.w),
      width: 1.sw < 400.w ? double.infinity : null,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Platform Occupancy Index',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF334155),
              letterSpacing: 1,
            ),
          ),
          4.verticalSpace,
          Text(
            'Calculated ratio of allocated seats vs. unleased space profiles.',
            style: TextStyle(fontSize: 11.sp, color: const Color(0xFF94A3B8)),
          ),
          16.verticalSpace,
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 96.w,
                  height: 96.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: 0.74,
                        strokeWidth: 7.w,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: const AlwaysStoppedAnimation(Color(0xFFE11D48)),
                      ),
                      Text(
                        '74%',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFBE123C),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                16.horizontalSpace,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(width: 10.w, height: 10.w, decoration: BoxDecoration(color: const Color(0xFFE11D48), borderRadius: BorderRadius.circular(2.r))),
                        8.horizontalSpace,
                        Text('74% Occupancies Committed', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155))),
                      ],
                    ),
                    8.verticalSpace,
                    Row(
                      children: [
                        Container(width: 10.w, height: 10.w, decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(2.r))),
                        8.horizontalSpace,
                        Text('26% Space Available Pool', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8))),
                      ],
                    ),
                    8.verticalSpace,
                    Text(
                      'Excellent rental yield trajectory.',
                      style: TextStyle(fontSize: 10.sp, fontStyle: FontStyle.italic, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          16.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: ElevatedButton.icon(
              onPressed: () => _showBanner('System report compiled successfully! Exporting XLS report to downloads.'),
              icon: Icon(Icons.auto_awesome_rounded, size: 13.w),
              label: Text(
                'Generate Audit Revenue Report',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────── HELPERS ────────────
  TextStyle _thStyle() => TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B));

  Widget _buildStatusBadge(BookingStatus status) {
    Color bg, text, border;
    String label;
    switch (status) {
      case BookingStatus.accepted:
        bg = const Color(0xFFECFDF5); text = const Color(0xFF047857); border = const Color(0xFFD1FAE5);
        label = 'accepted';
      case BookingStatus.pending:
        bg = const Color(0xFFFFFBEB); text = const Color(0xFFB45309); border = const Color(0xFFFEF3C7);
        label = 'pending';
      case BookingStatus.rejected:
        bg = const Color(0xFFFFF1F2); text = const Color(0xFFBE123C); border = const Color(0xFFFECDD3);
        label = 'rejected';
      case BookingStatus.cancelled:
        bg = const Color(0xFFF1F5F9); text = const Color(0xFF475569); border = const Color(0xFFE2E8F0);
        label = 'cancelled';
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.bold,
          color: text,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _DocTile extends StatelessWidget {
  final String emoji;
  final String label;

  const _DocTile({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: 12.sp)),
            Text(
              label,
              style: TextStyle(fontSize: 8.sp, fontWeight: FontWeight.bold, color: const Color(0xFF4338CA)),
              ),
            ],
          ),
        ),
      );
  }
}

class _KpiCardDark extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final double? width;

  const _KpiCardDark({
    required this.label, required this.value, required this.icon,
    required this.iconColor, required this.bgColor, this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? (1.sw > 500 ? null : double.infinity),
      constraints: BoxConstraints(minWidth: width == null ? 160.w : double.infinity),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 1,
                  ),
                ),
                4.verticalSpace,
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, size: 18.w, color: iconColor),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color? valueColor;
  final double? width;

  const _KpiCard({
    required this.label, required this.value, required this.icon,
    required this.iconColor, this.valueColor, this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? (1.sw > 500 ? null : double.infinity),
      constraints: BoxConstraints(minWidth: width == null ? 160.w : double.infinity),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 1,
                  ),
                ),
                4.verticalSpace,
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: valueColor ?? const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, size: 18.w, color: iconColor),
          ),
        ],
      ),
    );
  }
}
