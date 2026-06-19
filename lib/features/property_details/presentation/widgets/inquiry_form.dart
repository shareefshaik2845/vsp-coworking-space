import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/utils/formatters.dart';
import '../../../catalog/domain/entities/property.dart';

class InquiryForm extends StatefulWidget {
  final Property property;

  const InquiryForm({super.key, required this.property});

  @override
  State<InquiryForm> createState() => _InquiryFormState();
}

class _InquiryFormState extends State<InquiryForm> {
  String _selectedCategory = 'site_visit';
  final _messageController = TextEditingController();
  final _dateController = TextEditingController();

  final List<Map<String, dynamic>> _categories = [
    {'value': 'site_visit', 'label': 'Site Inspection', 'icon': Icons.visibility_outlined},
    {'value': 'pricing', 'label': 'Brochure/Pricing', 'icon': Icons.description_outlined},
    {'value': 'negotiation', 'label': 'Bid Negotiation', 'icon': Icons.handshake_outlined},
    {'value': 'general', 'label': 'General Info', 'icon': Icons.info_outline},
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Send Inquiry', style: Theme.of(context).textTheme.titleLarge),
          16.verticalSpace,
          Text(
            'Price: ${Formatters.formatPrice(widget.property.price, widget.property.country)}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.primary),
          ),
          16.verticalSpace,
          Text('Inquiry Type', style: Theme.of(context).textTheme.titleSmall),
          12.verticalSpace,
          Row(
            children: _categories.map((cat) {
              final isSelected = _selectedCategory == cat['value'];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat['value']),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Icon(cat['icon'], size: 18.w, color: isSelected ? AppColors.primary : AppColors.textSecondary),
                          4.verticalSpace,
                          Text(
                            cat['label'],
                            style: TextStyle(
                              fontSize: 9.sp,
                              color: isSelected ? AppColors.primary : AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedCategory == 'site_visit') ...[
            16.verticalSpace,
            AppTextField(
              controller: _dateController,
              label: 'Preferred Date',
              hint: 'YYYY-MM-DD',
              readOnly: true,
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (date != null) {
                  _dateController.text = date.toIso8601String().split('T').first;
                }
              },
            ),
          ],
          16.verticalSpace,
          AppTextField(
            controller: _messageController,
            label: 'Message (optional)',
            hint: 'Any specific questions...',
            maxLines: 3,
          ),
          16.verticalSpace,
          AppButton(
            label: 'Send Inquiry',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Inquiry sent successfully!'), backgroundColor: AppColors.success));
            },
          ),
        ],
      ),
    );
  }
}
