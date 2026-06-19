import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../catalog/domain/entities/property.dart';
import '../../../catalog/presentation/bloc/catalog_bloc.dart';
import '../../../booking/domain/entities/booking.dart';
import '../../../booking/presentation/bloc/booking_bloc.dart';
import '../../../authentication/domain/entities/user_profile.dart';

final _mockUsers = [
  UserProfile(
    id: 'usr-1', firstName: 'Shaik', lastName: 'Shareef', name: 'Shaik Shareef',
    email: 'shareefshaik2845@gmail.com', phone: '8106384830', role: UserRole.user,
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
                  _buildHeader(),
                  AppSpacing.xxl.verticalSpace,
                  _buildKpiRow(properties, bookings),
                  AppSpacing.xxl.verticalSpace,
                  _buildTabBar(properties, bookings),
                  AppSpacing.lg.verticalSpace,
                  _buildBanner(),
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

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 40.w, height: 40.w,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(Icons.dashboard_rounded, size: 20.w, color: Colors.white),
        ),
        AppSpacing.lg.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin Dashboard', style: AppTextStyles.h3),
              2.verticalSpace,
              Text(
                'Platform oversight & management',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBanner() {
    if (_bannerMsg.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: AppSpacing.lg.h),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w, vertical: AppSpacing.sm.h),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, size: 16.w, color: AppColors.error),
          AppSpacing.sm.horizontalSpace,
          Expanded(
            child: Text(_bannerMsg, style: AppTextStyles.captionBold.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiRow(List<Property> properties, List<Booking> bookings) {
    final pendingProps = _pendingProps(properties);
    final verifiedCount = _verifiedCount(properties);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 500;
        return Wrap(
          spacing: Responsive.wrapSpacing(context).w,
          runSpacing: Responsive.wrapRunSpacing(context).h,
          children: [
            _KpiCard(
              label: 'Gross Revenue',
              value: '₹${_totalRevenue(bookings).toInt()}',
              icon: Icons.trending_up_rounded,
              gradientColors: [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
              width: isWide ? null : double.infinity,
            ),
            _KpiCard(
              label: 'Verified Assets',
              value: '$verifiedCount / ${properties.length}',
              subtitle: 'Lease Registry',
              icon: Icons.verified_rounded,
              gradientColors: [const Color(0xFF059669), const Color(0xFF10B981)],
              width: isWide ? null : double.infinity,
            ),
            _KpiCard(
              label: 'Pending Queue',
              value: '${pendingProps.length}',
              subtitle: 'Awaiting verification',
              icon: Icons.hourglass_empty_rounded,
              gradientColors: pendingProps.isNotEmpty
                  ? [const Color(0xFFD97706), const Color(0xFFF59E0B)]
                  : [const Color(0xFF64748B), const Color(0xFF94A3B8)],
              width: isWide ? null : double.infinity,
            ),
            _KpiCard(
              label: 'Ecosystem Users',
              value: '${_mockUsers.length}',
              subtitle: 'Active participants',
              icon: Icons.people_rounded,
              gradientColors: [const Color(0xFF2563EB), const Color(0xFF3B82F6)],
              width: isWide ? null : double.infinity,
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabBar(List<Property> properties, List<Booking> bookings) {
    final tabs = [
      ('verification', 'Verifications', _pendingProps(properties).length, Icons.verified_outlined),
      ('bookings', 'Bookings', bookings.length, Icons.calendar_month_outlined),
      ('users', 'Users', _mockUsers.length, Icons.people_outline),
      ('reports', 'Reports', null, Icons.analytics_outlined),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((t) {
            final isSelected = _activeTab == t.$1;
            return GestureDetector(
              onTap: () => setState(() => _activeTab = t.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w, vertical: AppSpacing.md.h),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.$4, size: 16.w, color: isSelected ? AppColors.primary : AppColors.textTertiary),
                    SizedBox(width: 6.w),
                    Text(t.$2, style: AppTextStyles.captionBold.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.textTertiary,
                    )),
                    if (t.$3 != null) ...[
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.borderLight,
                          borderRadius: BorderRadius.circular(50.r),
                        ),
                        child: Text('${t.$3}', style: AppTextStyles.small.copyWith(
                          color: isSelected ? AppColors.primary : AppColors.textTertiary,
                        )),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildVerificationTab(List<Property> properties) {
    final pendingProps = _pendingProps(properties);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'New Listings Awaiting Verification',
          subtitle: 'Inspect occupancy licenses, deeds, and fire safety certs before publishing.',
          count: pendingProps.length,
        ),
        AppSpacing.lg.verticalSpace,
        if (pendingProps.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxxl.h),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 48.w, color: AppColors.success),
                AppSpacing.md.verticalSpace,
                Text('All Clear', style: AppTextStyles.h3),
                4.verticalSpace,
                Text(
                  'Verification queue is empty. All properties are online.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          )
        else
          ...pendingProps.map((p) => Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.lg.h),
            child: _buildVerificationCard(p),
          )),
      ],
    );
  }

  Widget _buildVerificationCard(Property p) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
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
                width: 72.w, height: 72.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
                  color: AppColors.borderLight,
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                  imageUrl: p.image,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) =>
                      Icon(Icons.business, size: 32.w, color: AppColors.textTertiary),
                ),
              ),
              AppSpacing.lg.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(p.name, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            'PENDING',
                            style: AppTextStyles.small.copyWith(
                              color: AppColors.warning,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        if (p.isBooked) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE11D48).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              'BOOKED',
                              style: AppTextStyles.small.copyWith(
                                color: const Color(0xFFE11D48),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    4.verticalSpace,
                    Text('${p.address}, ${p.city}', style: AppTextStyles.caption),
                    2.verticalSpace,
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 2.h,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_outline, size: 12.w, color: AppColors.textHint),
                            4.horizontalSpace,
                            Flexible(child: Text(p.ownerName, style: AppTextStyles.caption, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.phone_outlined, size: 12.w, color: AppColors.textHint),
                            4.horizontalSpace,
                            Flexible(child: Text(p.ownerPhone, style: AppTextStyles.caption, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.md.verticalSpace,
          Container(
            padding: EdgeInsets.all(AppSpacing.md.w),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
            ),
            child: Row(
              children: [
                _DocBadge(icon: Icons.description_outlined, label: 'Deed'),
                SizedBox(width: AppSpacing.sm.w),
                _DocBadge(icon: Icons.verified_outlined, label: 'License'),
                SizedBox(width: AppSpacing.sm.w),
                _DocBadge(icon: Icons.local_fire_department_outlined, label: 'Fire NOC'),
              ],
            ),
          ),
          AppSpacing.md.verticalSpace,
          Wrap(
            spacing: AppSpacing.sm.w,
            runSpacing: AppSpacing.sm.h,
            alignment: WrapAlignment.end,
            children: [
              SizedBox(
                height: 36.h,
                child: OutlinedButton.icon(
                  onPressed: _isPending ? null : () => _verifyAction(p, false),
                  icon: Icon(Icons.close_rounded, size: 14.w),
                  label: Text('Reject', style: AppTextStyles.buttonSmall),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: BorderSide(color: AppColors.accent.withValues(alpha: 0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r)),
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
                  ),
                ),
              ),
              SizedBox(
                height: 36.h,
                child: ElevatedButton.icon(
                  onPressed: _isPending ? null : () => _verifyAction(p, true),
                  icon: _isPending
                      ? SizedBox(width: 14.w, height: 14.w, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(Icons.check_rounded, size: 14.w),
                  label: Text('Approve', style: AppTextStyles.buttonSmall),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r)),
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsTab(List<Booking> bookings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _SectionHeader(
                title: 'Booking Ledger',
                subtitle: 'Active, completed, and cancelled tenant agreements.',
                count: bookings.length,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _BookingStatDot(label: '${_activeBookings(bookings)} Active', color: AppColors.success),
                    SizedBox(width: AppSpacing.lg.w),
                    _BookingStatDot(label: '${_completedBookings(bookings)} Completed', color: AppColors.primary),
                    SizedBox(width: AppSpacing.lg.w),
                    _BookingStatDot(label: '${_cancelledBookings(bookings)} Cancelled', color: AppColors.accent),
                  ],
                ),
              ),
            ),
          ],
        ),
        AppSpacing.lg.verticalSpace,
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: bookings.length,
          separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
          itemBuilder: (context, index) {
            final b = bookings[index];
            return Container(
              padding: EdgeInsets.all(AppSpacing.lg.w),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(b.id, style: AppTextStyles.small.copyWith(fontWeight: FontWeight.bold, color: AppColors.secondary, fontFamily: 'monospace')),
                      ),
                      _buildStatusBadge(b.status),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.propertyName, style: AppTextStyles.bodyMedium),
                            2.verticalSpace,
                            Text(b.propertyAddress, style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.lg.w),
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.userName, style: AppTextStyles.bodyMedium),
                            2.verticalSpace,
                            Text(b.userPhone, style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 12.w, color: AppColors.textHint),
                          4.horizontalSpace,
                          Wrap(
                            spacing: AppSpacing.md.w,
                            runSpacing: 2.h,
                            children: [
                              Text(b.date, style: AppTextStyles.caption),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.access_time_rounded, size: 12.w, color: AppColors.textHint),
                                  4.horizontalSpace,
                                  Text('${b.timeSlot} (${b.duration})', style: AppTextStyles.caption),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.sm.h),
                      Row(
                        children: [
                          const Spacer(),
                          Text('₹${b.totalAmount.toInt()}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildUsersTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Ecosystem Participants',
          subtitle: 'Commercial owners, brokers, and enterprise tenants.',
          count: _mockUsers.length,
        ),
        AppSpacing.lg.verticalSpace,
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 600 ? 2 : 1;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                childAspectRatio: 2.6,
                crossAxisSpacing: AppSpacing.lg.w,
                mainAxisSpacing: AppSpacing.lg.h,
              ),
              itemCount: _mockUsers.length,
              itemBuilder: (context, index) => _buildUserCard(_mockUsers[index]),
            );
          },
        ),
      ],
    );
  }

  Widget _buildUserCard(UserProfile u) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.w, height: 44.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(u.name[0].toUpperCase(), style: AppTextStyles.subtitle.copyWith(color: Colors.white)),
            ),
          ),
          AppSpacing.md.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(u.name, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis)),
                    SizedBox(width: AppSpacing.sm.w),
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(u.role.name.toUpperCase(),
                          style: AppTextStyles.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                2.verticalSpace,
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Icon(Icons.email_outlined, size: 12.w, color: AppColors.textHint),
                      4.horizontalSpace,
                      Text(u.email, style: AppTextStyles.caption),
                      if (u.company != null) ...[
                        SizedBox(width: AppSpacing.md.w),
                        Icon(Icons.business_outlined, size: 12.w, color: AppColors.textHint),
                        4.horizontalSpace,
                        Text(u.company!, style: AppTextStyles.caption),
                      ],
                    ],
                  ),
                ),
                2.verticalSpace,
                Row(
                  children: [
                    Icon(Icons.phone_outlined, size: 12.w, color: AppColors.textHint),
                    4.horizontalSpace,
                    Flexible(child: Text(u.phone, style: AppTextStyles.caption, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 30.h,
                child: OutlinedButton(
                  onPressed: () => _showBanner('User account ${u.name} suspended.'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: BorderSide(color: AppColors.accent.withValues(alpha: 0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text('Suspend', style: AppTextStyles.small),
                ),
              ),
              4.verticalSpace,
              SizedBox(
                height: 30.h,
                child: ElevatedButton(
                  onPressed: () => _showBanner('User account ${u.name} marked as VIP.'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success.withValues(alpha: 0.1),
                    foregroundColor: AppColors.success,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                    visualDensity: VisualDensity.compact,
                    elevation: 0,
                  ),
                  child: Text('Verify', style: AppTextStyles.small),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Reports & Analytics',
          subtitle: 'Live platform performance, occupancy indices, and asset yields.',
          count: null,
        ),
        AppSpacing.lg.verticalSpace,
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 500;
            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildBarChartCard()),
                  SizedBox(width: AppSpacing.xxl.w),
                  Expanded(child: _buildOccupancyCard()),
                ],
              );
            }
            return Column(
              children: [
                _buildBarChartCard(),
                SizedBox(height: AppSpacing.xxl.h),
                _buildOccupancyCard(),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildBarChartCard() {
    final segments = [
      ('Coworking Spaces', 0.85, '₹4.5L', AppColors.primary),
      ('Meeting Rooms', 0.65, '₹1.8L', AppColors.warning),
      ('Conference Halls', 0.40, '₹1.0L', AppColors.success),
      ('Commercial Office', 0.30, '₹3.5L', AppColors.accent),
    ];

    return Container(
      padding: EdgeInsets.all(AppSpacing.xl.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, size: 16.w, color: AppColors.primary),
              SizedBox(width: AppSpacing.sm.w),
              Text('Segment Demand', style: AppTextStyles.bodyMedium),
            ],
          ),
          AppSpacing.lg.verticalSpace,
          ...segments.map((s) => Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(s.$1, style: AppTextStyles.captionBold),
                    Text('${s.$3}  ${(s.$2 * 100).toInt()}%', style: AppTextStyles.small.copyWith(fontFamily: 'monospace')),
                  ],
                ),
                6.verticalSpace,
                ClipRRect(
                  borderRadius: BorderRadius.circular(50.r),
                  child: LinearProgressIndicator(
                    value: s.$2,
                    minHeight: 8.h,
                    backgroundColor: AppColors.borderLight,
                    valueColor: AlwaysStoppedAnimation(s.$4),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildOccupancyCard() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.xl.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pie_chart_rounded, size: 16.w, color: AppColors.primary),
              SizedBox(width: AppSpacing.sm.w),
              Text('Occupancy Index', style: AppTextStyles.bodyMedium),
            ],
          ),
          4.verticalSpace,
          Text(
            'Ratio of allocated seats vs unleased space.',
            style: AppTextStyles.caption,
          ),
          AppSpacing.lg.verticalSpace,
          Row(
            children: [
              SizedBox(
                width: 96.w, height: 96.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: 0.74,
                      strokeWidth: 8.w,
                      backgroundColor: AppColors.borderLight,
                      valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('74%', style: AppTextStyles.h2.copyWith(color: AppColors.accent)),
                        Text('filled', style: AppTextStyles.small.copyWith(color: AppColors.textHint)),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.xxl.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LegendItem(color: AppColors.accent, label: 'Occupied (74%)'),
                  SizedBox(height: AppSpacing.md.h),
                  _LegendItem(color: AppColors.borderLight, label: 'Available (26%)'),
                  SizedBox(height: AppSpacing.md.h),
                  Text(
                    'Strong rental yield trajectory',
                    style: AppTextStyles.small.copyWith(fontStyle: FontStyle.italic, color: AppColors.textHint),
                  ),
                ],
              ),
            ],
          ),
          AppSpacing.lg.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: ElevatedButton.icon(
              onPressed: () => _showBanner('Report compiled! Exporting XLS.'),
              icon: Icon(Icons.download_rounded, size: 16.w),
              label: Text('Export Report', style: AppTextStyles.button),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BookingStatus status) {
    Color bg, text, borderColor;
    String label;
    switch (status) {
      case BookingStatus.accepted:
        bg = AppColors.success.withValues(alpha: 0.1);
        text = AppColors.success;
        borderColor = AppColors.success.withValues(alpha: 0.2);
        label = 'accepted';
      case BookingStatus.pending:
        bg = AppColors.warning.withValues(alpha: 0.1);
        text = AppColors.warning;
        borderColor = AppColors.warning.withValues(alpha: 0.2);
        label = 'pending';
      case BookingStatus.rejected:
        bg = AppColors.accent.withValues(alpha: 0.1);
        text = AppColors.accent;
        borderColor = AppColors.accent.withValues(alpha: 0.2);
        label = 'rejected';
      case BookingStatus.cancelled:
        bg = AppColors.borderLight;
        text = AppColors.textSecondary;
        borderColor = AppColors.border;
        label = 'cancelled';
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: AppTextStyles.small.copyWith(color: text, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final int? count;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: AppTextStyles.bodyMedium),
            if (count != null) ...[
              SizedBox(width: AppSpacing.sm.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(50.r),
                ),
                child: Text('$count', style: AppTextStyles.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        ),
        2.verticalSpace,
        Text(subtitle, style: AppTextStyles.caption),
      ],
    );
  }
}

class _DocBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DocBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16.w, color: AppColors.primary),
            2.verticalSpace,
            Text(label, style: AppTextStyles.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final double? width;

  const _KpiCard({
    required this.label,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.gradientColors,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? (1.sw > 500 ? null : double.infinity),
      constraints: BoxConstraints(minWidth: width == null ? 180.w : double.infinity),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppSpacing.radiusMd.r),
                  bottomLeft: Radius.circular(AppSpacing.radiusMd.r),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(label, style: AppTextStyles.small.copyWith(color: AppColors.textTertiary)),
                          4.verticalSpace,
                          Text(value, style: AppTextStyles.h2),
                          if (subtitle != null) ...[
                            2.verticalSpace,
                            Text(subtitle!, style: AppTextStyles.small.copyWith(color: AppColors.textHint)),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      width: 44.w, height: 44.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradientColors.map((c) => c.withValues(alpha: 0.1)).toList(),
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
                      ),
                      child: Icon(icon, size: 20.w, color: gradientColors.first),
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
}

class _BookingStatDot extends StatelessWidget {
  final String label;
  final Color color;

  const _BookingStatDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8.w, height: 8.w, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        SizedBox(width: 4.w),
        Text(label, style: AppTextStyles.small),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12.w, height: 12.w, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3.r))),
        SizedBox(width: AppSpacing.sm.w),
        Text(label, style: AppTextStyles.captionBold),
      ],
    );
  }
}
