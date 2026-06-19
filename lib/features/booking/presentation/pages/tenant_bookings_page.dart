import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/booking.dart';
import '../../../catalog/domain/entities/property.dart';
import '../bloc/booking_bloc.dart';
import '../widgets/reschedule_bottom_sheet.dart';
import '../widgets/cancel_booking_dialog.dart';

class TenantBookingsPage extends StatefulWidget {
  final List<Property> properties;

  const TenantBookingsPage({
    super.key,
    required this.properties,
  });

  @override
  State<TenantBookingsPage> createState() => _TenantBookingsPageState();
}

class _TenantBookingsPageState extends State<TenantBookingsPage> {
  Color _statusColor(String status) {
    switch (status) {
      case 'accepted': return const Color(0xFF059669);
      case 'pending': return const Color(0xFFD97706);
      case 'rejected': return const Color(0xFFE11D48);
      default: return const Color(0xFF64748B);
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'accepted': return const Color(0xFFECFDF5);
      case 'pending': return const Color(0xFFFFFBEB);
      case 'rejected': return const Color(0xFFFEF2F2);
      default: return const Color(0xFFF1F5F9);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('My Bookings', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocBuilder<BookingBloc, BookingState>(
          builder: (context, state) {
            final bookings = state.bookings;
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step 12: My Bookings & Contracts Tracker',
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                  ),
                  4.verticalSpace,
                  Text(
                    'View real-time tenancy contracts, cancel leases, or adjust timings dynamically.',
                    style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B)),
                  ),
                  24.verticalSpace,
                  if (bookings.isEmpty)
                    _buildEmptyState()
                  else
                    ...bookings.map((booking) => _buildBookingCard(booking)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(32.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline, size: 32.w, color: const Color(0xFF94A3B8)),
          12.verticalSpace,
          Text(
            'No bookings scheduled yet',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF475569)),
          ),
          8.verticalSpace,
          Text(
            'Apply custom filters on our commercial pool and execute your first booking.',
            style: TextStyle(fontSize: 12.sp, color: const Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    final statusStr = booking.status.name;
    final canCancel = statusStr != 'cancelled' && statusStr != 'rejected';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  booking.propertyImage,
                  width: 64.w,
                  height: 64.w,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 64.w, height: 64.w,
                    color: const Color(0xFFF1F5F9),
                    child: Icon(Icons.image, color: const Color(0xFF94A3B8)),
                  ),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            booking.id,
                            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: const Color(0xFF64748B)),
                          ),
                        ),
                        8.horizontalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: _statusBg(statusStr),
                            borderRadius: BorderRadius.circular(4.r),
                            border: Border.all(color: _statusColor(statusStr).withOpacity(0.3)),
                          ),
                          child: Text(
                            statusStr,
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.bold,
                              color: _statusColor(statusStr),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    4.verticalSpace,
                    Text(
                      booking.propertyName,
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    4.verticalSpace,
                    Wrap(
                      spacing: 12.w,
                      children: [
                        _buildMiniChip(Icons.calendar_today_outlined, booking.date),
                        _buildMiniChip(Icons.access_time, booking.timeSlot),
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
          12.verticalSpace,
          Divider(color: const Color(0xFFF1F5F9), height: 1),
          12.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Value Paid',
                    style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: const Color(0xFF94A3B8), letterSpacing: 0.5),
                  ),
                  Text(
                    '₹${booking.totalAmount.toInt().toString()}',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                  ),
                ],
              ),
              Row(
                children: [
                  if (canCancel) ...[
                    _buildActionButton(
                      'Cancel Booking',
                      Icons.cancel_outlined,
                      const Color(0xFFE11D48),
                      () => CancelBookingDialog.show(context, booking),
                    ),
                    8.horizontalSpace,
                    _buildActionButton(
                      'Reschedule',
                      Icons.replay,
                      const Color(0xFF64748B),
                      () => RescheduleBottomSheet.show(context, booking),
                    ),
                    8.horizontalSpace,
                  ],
                  _buildActionButton(
                    'View Invoice',
                    Icons.visibility,
                    Colors.white,
                    () {},
                    bgColor: const Color(0xFF0F172A),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11.w, color: const Color(0xFF94A3B8)),
        4.horizontalSpace,
        Text(text, style: TextStyle(fontSize: 10.sp, color: const Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onPressed, {Color? bgColor}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: bgColor ?? Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: bgColor == null ? Border.all(color: color.withOpacity(0.3)) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12.w, color: bgColor != null ? Colors.white : color),
            4.horizontalSpace,
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: bgColor != null ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
