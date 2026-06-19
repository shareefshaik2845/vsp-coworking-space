import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../catalog/domain/entities/property.dart';

class BookingForm extends StatefulWidget {
  final Property property;

  const BookingForm({super.key, required this.property});

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  String? _selectedDate;
  String _selectedDuration = 'hourly';
  String? _selectedSlot;
  int _quantity = 1;
  final String _subscriptionPlan = 'Free';

  final List<String> _dates = [
    '2025-06-15', '2025-06-16', '2025-06-17', '2025-06-18', '2025-06-19',
  ];
  final List<String> _blockedDates = ['2025-06-17'];
  final List<String> _durations = ['hourly', 'daily', 'weekly', 'monthly'];
  final List<Map<String, String>> _slots = [
    {'time': '09:00 AM - 01:00 PM', 'status': 'available'},
    {'time': '10:00 AM - 02:00 PM', 'status': 'available'},
    {'time': '11:00 AM - 03:00 PM', 'status': 'booked'},
    {'time': '12:00 PM - 04:00 PM', 'status': 'available'},
    {'time': '01:00 PM - 05:00 PM', 'status': 'blocked'},
    {'time': '02:00 PM - 06:00 PM', 'status': 'available'},
    {'time': '03:00 PM - 07:00 PM', 'status': 'available'},
  ];

  double get _basePrice {
    switch (_selectedDuration) {
      case 'hourly': return widget.property.price / 10;
      case 'daily': return widget.property.price;
      case 'weekly': return widget.property.price * 5.5;
      case 'monthly': return widget.property.price * 22;
      default: return widget.property.price;
    }
  }

  double get _subtotal => _basePrice * _quantity;
  double get _discount {
    if (_subscriptionPlan == 'Executive Pass' && widget.property.category.value == 'coworking') {
      return _subtotal * 0.1;
    }
    if (_subscriptionPlan == 'Corporate VIP' &&
        (widget.property.category.value == 'coworking' || widget.property.category.value == 'rent_commercial')) {
      return _subtotal * 0.2;
    }
    return 0;
  }
  double get _tax => (_subtotal - _discount) * AppConstants.taxRate;
  double get _total => _subtotal - _discount + _tax;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Book This Space', style: Theme.of(context).textTheme.titleLarge),
          16.verticalSpace,
          Text('Select Date', style: Theme.of(context).textTheme.titleSmall),
          8.verticalSpace,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _dates.map((date) {
                final isBlocked = _blockedDates.contains(date);
                final isSelected = _selectedDate == date;
                return GestureDetector(
                  onTap: isBlocked ? null : () => setState(() => _selectedDate = date),
                  child: Container(
                    width: 72.w,
                    padding: EdgeInsets.all(10.w),
                    margin: EdgeInsets.only(right: 8.w),
                    decoration: BoxDecoration(
                      color: isBlocked
                          ? AppColors.divider
                          : isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: isBlocked ? AppColors.error.withValues(alpha: 0.3)
                            : isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          date.split('-').last,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: isBlocked ? AppColors.textHint
                                : isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          _getDayName(date),
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: isBlocked ? AppColors.textHint
                                : isSelected ? Colors.white70 : AppColors.textSecondary,
                          ),
                        ),
                        if (isBlocked)
                          Text('Full', style: TextStyle(fontSize: 8.sp, color: AppColors.error)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          16.verticalSpace,
          Text('Duration', style: Theme.of(context).textTheme.titleSmall),
          8.verticalSpace,
          Row(
            children: _durations.map((d) {
              final isSelected = _selectedDuration == d;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: ChoiceChip(
                    label: Text(d[0].toUpperCase() + d.substring(1), style: TextStyle(fontSize: 11.sp)),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedDuration = d),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedDuration == 'hourly') ...[
            16.verticalSpace,
            Text('Time Slot', style: Theme.of(context).textTheme.titleSmall),
            8.verticalSpace,
            ...(_slots.map((slot) {
              final status = slot['status']!;
              final time = slot['time']!;
              final isSelected = _selectedSlot == time;
              final canSelect = status == 'available';

              return GestureDetector(
                onTap: canSelect ? () => setState(() => _selectedSlot = time) : null,
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  margin: EdgeInsets.only(bottom: 8.h),
                  decoration: BoxDecoration(
                    color: canSelect
                        ? isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.white
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: isSelected ? AppColors.primary
                          : status == 'blocked' ? AppColors.error.withValues(alpha: 0.3)
                          : status == 'booked' ? AppColors.warning.withValues(alpha: 0.3)
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        canSelect ? Icons.access_time : Icons.block,
                        size: 16.w,
                        color: canSelect
                            ? isSelected ? AppColors.primary : AppColors.textSecondary
                            : AppColors.textHint,
                      ),
                      8.horizontalSpace,
                      Text(time, style: Theme.of(context).textTheme.bodyMedium),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: status == 'available'
                              ? AppColors.success.withValues(alpha: 0.1)
                              : status == 'booked'
                                  ? AppColors.warning.withValues(alpha: 0.1)
                                  : AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          status[0].toUpperCase() + status.substring(1),
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: status == 'available'
                                ? AppColors.success
                                : status == 'booked'
                                    ? AppColors.warning
                                    : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList()),
          ],
          16.verticalSpace,
          if (_selectedDate != null && (_selectedDuration != 'hourly' || _selectedSlot != null))
            _buildPriceSummary(),
        ],
      ),
    );
  }

  Widget _buildPriceSummary() {
    return AppCard(
      child: Column(
        children: [
          _PriceRow(label: 'Base Price', value: Formatters.formatPrice(_basePrice, 'India')),
          _PriceRow(label: 'Quantity', value: 'x$_quantity'),
          _PriceRow(label: 'Subtotal', value: Formatters.formatPrice(_subtotal, 'India')),
          if (_discount > 0) ...[
            Divider(color: AppColors.divider),
            _PriceRow(label: 'Discount', value: '-${Formatters.formatPrice(_discount, 'India')}', color: AppColors.success),
          ],
          Divider(color: AppColors.divider),
          _PriceRow(label: 'GST (18%)', value: Formatters.formatPrice(_tax, 'India')),
          Divider(color: AppColors.divider, thickness: 1.5),
          _PriceRow(label: 'Total', value: Formatters.formatPrice(_total, 'India'), isBold: true),
          16.verticalSpace,
          AppButton(
            label: 'Proceed to Payment',
            onPressed: () => _showPaymentModal(context),
          ),
        ],
      ),
    );
  }

  void _showPaymentModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PaymentContent(
        property: widget.property,
        total: _total,
        subtotal: _subtotal,
        taxes: _tax,
        date: _selectedDate ?? '',
        slot: _selectedSlot ?? 'Full Day',
        duration: _selectedDuration,
      ),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  String _getDayName(String date) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    try {
      final dt = DateTime.parse(date);
      return days[dt.weekday - 1];
    } catch (_) {
      return '';
    }
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  const _PriceRow({required this.label, required this.value, this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: (isBold ? Theme.of(context).textTheme.titleMedium : Theme.of(context).textTheme.bodyMedium)?.copyWith(color: color)),
          Text(value, style: (isBold ? Theme.of(context).textTheme.titleMedium : Theme.of(context).textTheme.bodyMedium)?.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: color ?? AppColors.textPrimary,
          )),
        ],
      ),
    );
  }
}

class _PaymentContent extends StatefulWidget {
  final Property property;
  final double total;
  final double subtotal;
  final double taxes;
  final String date;
  final String slot;
  final String duration;

  const _PaymentContent({
    required this.property,
    required this.total,
    required this.subtotal,
    required this.taxes,
    required this.date,
    required this.slot,
    required this.duration,
  });

  @override
  State<_PaymentContent> createState() => _PaymentContentState();
}

class _PaymentContentState extends State<_PaymentContent> {
  String _selectedMethod = 'UPI';
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  final _upiController = TextEditingController();
  String? _selectedBank;

  @override
  void dispose() {
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment', style: Theme.of(context).textTheme.headlineSmall),
          16.verticalSpace,
          Row(
            children: [
              _PaymentMethodChip('UPI', Icons.qr_code, _selectedMethod == 'UPI'),
              8.horizontalSpace,
              _PaymentMethodChip('Card', Icons.credit_card, _selectedMethod == 'Card'),
              8.horizontalSpace,
              _PaymentMethodChip('Net Banking', Icons.account_balance, _selectedMethod == 'Net Banking'),
            ],
          ),
          16.verticalSpace,
          if (_selectedMethod == 'UPI') _buildUpiForm(),
          if (_selectedMethod == 'Card') _buildCardForm(),
          if (_selectedMethod == 'Net Banking') _buildNetBankingForm(),
          16.verticalSpace,
          Divider(color: AppColors.divider),
          _PriceRow(label: 'Subtotal', value: Formatters.formatPrice(widget.subtotal, 'India')),
          _PriceRow(label: 'GST (18%)', value: Formatters.formatPrice(widget.taxes, 'India')),
          Divider(color: AppColors.divider),
          _PriceRow(label: 'Total', value: Formatters.formatPrice(widget.total, 'India'), isBold: true),
          16.verticalSpace,
          AppButton(
            label: 'Pay ${Formatters.formatPrice(widget.total, 'India')}',
            onPressed: () => _onPaymentSuccess(context),
          ),
          8.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildUpiForm() {
    return TextField(
      controller: _upiController,
      decoration: InputDecoration(
        hintText: 'Enter UPI ID (e.g., name@upi)',
        prefixIcon: const Icon(Icons.payments_outlined),
      ),
    );
  }

  Widget _buildCardForm() {
    return Column(
      children: [
        TextField(
          controller: _cardNameController,
          decoration: const InputDecoration(hintText: 'Cardholder Name', prefixIcon: Icon(Icons.person_outline)),
          textInputAction: TextInputAction.next,
        ),
        12.verticalSpace,
        TextField(
          controller: _cardNumberController,
          decoration: const InputDecoration(hintText: 'Card Number', prefixIcon: Icon(Icons.credit_card_outlined)),
          keyboardType: TextInputType.number,
          maxLength: 19,
          textInputAction: TextInputAction.next,
          onChanged: (v) {
            final digits = v.replaceAll(RegExp(r'\s+'), '');
            if (digits.length > 16) return;
            final buf = StringBuffer();
            for (var i = 0; i < digits.length; i++) {
              if (i > 0 && i % 4 == 0) buf.write(' ');
              buf.write(digits[i]);
            }
            if (v != buf.toString()) {
              _cardNumberController.value = TextEditingValue(
                text: buf.toString(),
                selection: TextSelection.collapsed(offset: buf.length),
              );
            }
          },
        ),
        12.verticalSpace,
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _cardExpiryController,
                decoration: const InputDecoration(hintText: 'MM/YY', prefixIcon: Icon(Icons.calendar_today_outlined)),
                keyboardType: TextInputType.datetime,
                textInputAction: TextInputAction.next,
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: TextField(
                controller: _cardCvvController,
                decoration: const InputDecoration(hintText: 'CVV', prefixIcon: Icon(Icons.lock_outline)),
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNetBankingForm() {
    final banks = ['SBI', 'HDFC', 'ICICI', 'Axis', 'Kotak', 'Yes Bank'];
    return Column(
      children: banks.map((bank) => RadioListTile<String>(
        title: Text(bank),
        value: bank,
        groupValue: _selectedBank,
        onChanged: (v) => setState(() => _selectedBank = v),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      )).toList(),
    );
  }

  void _onPaymentSuccess(BuildContext context) {
    Navigator.pop(context);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking confirmed!'), backgroundColor: AppColors.success));
  }

  Widget _PaymentMethodChip(String label, IconData icon, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMethod = label),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20.w, color: isSelected ? AppColors.primary : AppColors.textSecondary),
              4.verticalSpace,
              Text(label, style: TextStyle(fontSize: 10.sp, color: isSelected ? AppColors.primary : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
