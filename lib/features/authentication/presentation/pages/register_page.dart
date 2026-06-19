import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/location_utils.dart';
import '../bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController(text: 'Shaik');
  final _lastNameController = TextEditingController(text: 'Shareef');
  final _phoneController = TextEditingController(text: '8106384830');
  final _emailController = TextEditingController(text: 'shareefshaik2845@gmail.com');
  final _passwordController = TextEditingController(text: 'secret123');
  final _confirmPasswordController = TextEditingController(text: 'secret123');
  final _cityController = TextEditingController(text: 'Hyderabad');
  final _companyController = TextEditingController(text: 'CRED Story Ltd');

  String _selectedCountry = 'India';
  bool _acceptedTerms = true;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  final List<String> _avatars = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=150&h=150&q=80',
    'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=150&h=150&q=80',
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&h=150&q=80',
    'https://images.unsplash.com/photo-1599566150163-29194dcaad36?auto=format&fit=crop&w=150&h=150&q=80',
  ];
  int _avatarIndex = 0;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      _showError('Please accept the terms to continue.');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('Passwords do not match.');
      return;
    }

    setState(() => _isSubmitting = true);
    context.read<AuthBloc>().add(AuthRegister(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      country: _selectedCountry,
      city: _cityController.text.trim(),
      company: _companyController.text.trim().isEmpty
          ? null
          : _companyController.text.trim(),
      avatar: _avatars[_avatarIndex],
    ));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, current) => prev.error != current.error,
      listener: (context, state) {
        if (state.error != null) setState(() => _isSubmitting = false);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.xxl.verticalSpace,
                GestureDetector(
                  onTap: () => context.read<AuthBloc>().add(const AuthSkipOnboarding()),
                  child: Container(
                    padding: EdgeInsets.all(AppSpacing.sm.w),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(Icons.arrow_back_rounded, size: 18.w, color: AppColors.textPrimary),
                  ),
                ),
                AppSpacing.xxl.verticalSpace,
                Row(
                  children: [
                    Container(
                      width: 48.w, height: 48.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(Icons.person_add_rounded, size: 22.w, color: Colors.white),
                    ),
                  ],
                ),
                AppSpacing.xl.verticalSpace,
                Text('Create Account', style: AppTextStyles.h1),
                4.verticalSpace,
                Text(
                  'Join VSP CoSpace and start exploring premium workspaces.',
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                ),
                AppSpacing.xxl.verticalSpace,
                Container(
                  padding: EdgeInsets.all(AppSpacing.xxl.w),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg.r),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Personal Information', style: AppTextStyles.captionBold.copyWith(color: AppColors.textTertiary, letterSpacing: 1)),
                        AppSpacing.lg.verticalSpace,
                        Row(
                          children: [
                            Expanded(child: _buildField(
                              label: 'First Name',
                              controller: _firstNameController,
                              hint: 'John',
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            )),
                            AppSpacing.md.horizontalSpace,
                            Expanded(child: _buildField(
                              label: 'Last Name',
                              controller: _lastNameController,
                              hint: 'Doe',
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            )),
                          ],
                        ),
                        AppSpacing.lg.verticalSpace,
                        _buildField(
                          label: 'Phone Number',
                          controller: _phoneController,
                          hint: '+1 555 123 4567',
                          keyboardType: TextInputType.phone,
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        AppSpacing.lg.verticalSpace,
                        _buildField(
                          label: 'Email Address',
                          controller: _emailController,
                          hint: 'john@company.com',
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Required';
                            if (!v.contains('@')) return 'Invalid email';
                            return null;
                          },
                        ),
                        AppSpacing.xl.verticalSpace,
                        Divider(color: AppColors.divider, height: 1),
                        AppSpacing.xl.verticalSpace,
                        Text('Security', style: AppTextStyles.captionBold.copyWith(color: AppColors.textTertiary, letterSpacing: 1)),
                        AppSpacing.lg.verticalSpace,
                        Row(
                          children: [
                            Expanded(child: _buildField(
                              label: 'Password',
                              controller: _passwordController,
                              hint: 'Create a strong password',
                              obscureText: _obscurePassword,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  size: 18.w, color: AppColors.textHint,
                                ),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
                            )),
                            AppSpacing.md.horizontalSpace,
                            Expanded(child: _buildField(
                              label: 'Confirm Password',
                              controller: _confirmPasswordController,
                              hint: 'Re-enter password',
                              obscureText: _obscureConfirm,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  size: 18.w, color: AppColors.textHint,
                                ),
                                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                              ),
                              validator: (v) {
                                if (v != _passwordController.text) return 'Does not match';
                                return null;
                              },
                            )),
                          ],
                        ),
                        AppSpacing.xl.verticalSpace,
                        Divider(color: AppColors.divider, height: 1),
                        AppSpacing.xl.verticalSpace,
                        Text('Location & Company', style: AppTextStyles.captionBold.copyWith(color: AppColors.textTertiary, letterSpacing: 1)),
                        AppSpacing.lg.verticalSpace,
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Country', style: AppTextStyles.label),
                                  6.verticalSpace,
                                  DropdownButtonFormField<String>(
                                    initialValue: _selectedCountry,
                                    decoration: _inputDecoration(),
                                    style: AppTextStyles.body,
                                    dropdownColor: AppColors.surface,
                                    items: LocationUtils.getCountries().map((c) {
                                      return DropdownMenuItem(
                                        value: c,
                                        child: Text(c, style: AppTextStyles.body),
                                      );
                                    }).toList(),
                                    onChanged: (v) => setState(() => _selectedCountry = v!),
                                  ),
                                ],
                              ),
                            ),
                            AppSpacing.md.horizontalSpace,
                            Expanded(child: _buildField(
                              label: 'City',
                              controller: _cityController,
                              hint: 'New York',
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            )),
                          ],
                        ),
                        AppSpacing.lg.verticalSpace,
                        _buildField(
                          label: 'Company (Optional)',
                          controller: _companyController,
                          hint: 'Your Company Ltd',
                        ),
                        AppSpacing.xl.verticalSpace,
                        Divider(color: AppColors.divider, height: 1),
                        AppSpacing.xl.verticalSpace,
                        Text('Profile Photo', style: AppTextStyles.captionBold.copyWith(color: AppColors.textTertiary, letterSpacing: 1)),
                        AppSpacing.lg.verticalSpace,
                        Row(
                          children: List.generate(_avatars.length, (i) {
                            final isSelected = i == _avatarIndex;
                            return GestureDetector(
                              onTap: () => setState(() => _avatarIndex = i),
                              child: Container(
                                margin: EdgeInsets.only(right: AppSpacing.md.w),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 56.w, height: 56.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : Colors.transparent,
                                      width: 2.5,
                                    ),
                                    boxShadow: isSelected ? [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(alpha: 0.25),
                                        blurRadius: 8,
                                      ),
                                    ] : null,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(28.r),
                                    child: CachedNetworkImage(
                                      imageUrl: _avatars[i],
                                      fit: BoxFit.cover,
                                      errorWidget: (_, _, _) => Container(
                                        color: AppColors.divider,
                                        child: Icon(Icons.person, color: AppColors.textHint),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        AppSpacing.xxl.verticalSpace,
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 20.w, height: 20.w,
                              child: Checkbox(
                                value: _acceptedTerms,
                                onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                                fillColor: WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.selected)) return AppColors.primary;
                                  return Colors.transparent;
                                }),
                                side: BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
                              ),
                            ),
                            AppSpacing.md.horizontalSpace,
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: AppTextStyles.caption.copyWith(fontSize: 12.sp),
                                  children: [
                                    TextSpan(text: 'I agree to the '),
                                    TextSpan(
                                      text: 'Terms of Service',
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 12.sp,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextSpan(text: ' and '),
                                    TextSpan(
                                      text: 'Privacy Policy',
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 12.sp,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.xxl.verticalSpace,
                        SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r)),
                            ),
                            child: _isSubmitting
                                ? SizedBox(
                                    width: 20.w, height: 20.w,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Create Account', style: AppTextStyles.button),
                                      SizedBox(width: AppSpacing.sm.w),
                                      Icon(Icons.arrow_forward_rounded, size: 18.w),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.xxxl.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        6.verticalSpace,
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: AppTextStyles.body,
          decoration: _inputDecoration().copyWith(hintText: hint, suffixIcon: suffix),
          validator: validator,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.background,
      contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w, vertical: AppSpacing.sm.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.textHint),
    );
  }
}
