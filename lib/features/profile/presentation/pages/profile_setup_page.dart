import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/routes/route_names.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/domain/entities/user_profile.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _companyController;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _companyController = TextEditingController(text: user?.company ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;

    final updated = user.copyWith(
      name: _nameController.text.trim(),
      firstName: _nameController.text.trim().split(' ').firstOrNull ?? '',
      lastName: _nameController.text.trim().split(' ').skip(1).join(' '),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      company: _companyController.text.trim().isEmpty
          ? null
          : _companyController.text.trim(),
      isProfileComplete: true,
    );

    context.read<AuthBloc>().add(AuthUpdateProfile(profile: updated));

    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _saved = false);
        context.go(RouteNames.catalog);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.user;
        final initial = (user?.name ?? 'U').characters.first.toUpperCase();
        final isWide = MediaQuery.of(context).size.width > 500;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            title: Text('Profile Setup', style: AppTextStyles.subtitle),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w, vertical: AppSpacing.xxl.h),
            child: Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: 600.w),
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
                child: Column(
                  children: [
                    Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(AppSpacing.radiusLg.r),
                          topRight: Radius.circular(AppSpacing.radiusLg.r),
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.96, end: 1.0).animate(
                              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                            ),
                            child: child,
                          ),
                        );
                      },
                      child: _saved
                          ? _buildSuccessState()
                          : _buildFormState(user, isWide, initial),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuccessState() {
    return Container(
      key: const ValueKey('success_state'),
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxxl.h, horizontal: AppSpacing.xxl.w),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 72.w, height: 72.w,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check_circle_rounded, color: AppColors.success, size: 44.w),
                  ),
                );
              },
            ),
            AppSpacing.xl.verticalSpace,
            Text('Profile Synchronized', style: AppTextStyles.h3),
            6.verticalSpace,
            Text('Your workspace profile setup is complete.', style: AppTextStyles.caption),
            AppSpacing.lg.verticalSpace,
            SizedBox(
              width: 140.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  backgroundColor: AppColors.success.withValues(alpha: 0.2),
                  color: AppColors.success,
                  minHeight: 4.h,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormState(UserProfile? user, bool isWide, String initial) {
    return Padding(
      key: const ValueKey('form_state'),
      padding: EdgeInsets.all(AppSpacing.xxl.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 60.w, height: 60.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: Center(
                      child: Text(initial, style: AppTextStyles.h2.copyWith(color: Colors.white)),
                    ),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                      ),
                      child: Icon(Icons.camera_alt, size: 11.w, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              AppSpacing.lg.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Step 1: Setup Workspace Profile', style: AppTextStyles.h3),
                    3.verticalSpace,
                    Text(
                      'Provide representative details to auto-populate legal rental invoices and QR receipts.',
                      style: AppTextStyles.caption.copyWith(height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.xl.verticalSpace,
          Divider(color: AppColors.divider, height: 1),
          AppSpacing.xl.verticalSpace,
          Form(
            key: _formKey,
            child: Column(
              children: [
                if (isWide) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildField(
                        label: 'Full Legal Name', controller: _nameController,
                        icon: Icons.person_outline, hint: 'E.g. Shaik Shareef',
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Legal name is required';
                          if (v.trim().split(' ').length < 2) return 'Please enter first and last name';
                          return null;
                        },
                      )),
                      AppSpacing.lg.horizontalSpace,
                      Expanded(child: _buildField(
                        label: 'Mobile Contact Number', controller: _phoneController,
                        icon: Icons.phone_outlined, hint: 'E.g. 8106384830',
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Phone number is required';
                          final clean = v.replaceAll(RegExp(r'[^0-9+]'), '');
                          if (clean.length < 10) return 'Enter a valid 10-digit number';
                          return null;
                        },
                      )),
                    ],
                  ),
                  AppSpacing.lg.verticalSpace,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildField(
                        label: 'Work Email Address', controller: _emailController,
                        icon: Icons.email_outlined, hint: 'E.g. ceo@credstory.com',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Email is required';
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(v.trim())) return 'Please enter a valid email';
                          return null;
                        },
                      )),
                      AppSpacing.lg.horizontalSpace,
                      Expanded(child: _buildField(
                        label: 'Company Name (Optional)', controller: _companyController,
                        icon: Icons.business_outlined, hint: 'E.g. CRED Story Ltd',
                      )),
                    ],
                  ),
                ] else ...[
                  _buildField(
                    label: 'Full Legal Name', controller: _nameController,
                    icon: Icons.person_outline, hint: 'E.g. Shaik Shareef',
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Legal name is required';
                      if (v.trim().split(' ').length < 2) return 'Please enter first and last name';
                      return null;
                    },
                  ),
                  AppSpacing.lg.verticalSpace,
                  _buildField(
                    label: 'Mobile Contact Number', controller: _phoneController,
                    icon: Icons.phone_outlined, hint: 'E.g. 8106384830',
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Phone number is required';
                      final clean = v.replaceAll(RegExp(r'[^0-9+]'), '');
                      if (clean.length < 10) return 'Enter a valid 10-digit number';
                      return null;
                    },
                  ),
                  AppSpacing.lg.verticalSpace,
                  _buildField(
                    label: 'Work Email Address', controller: _emailController,
                    icon: Icons.email_outlined, hint: 'E.g. ceo@credstory.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email is required';
                      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                      if (!emailRegex.hasMatch(v.trim())) return 'Please enter a valid email';
                      return null;
                    },
                  ),
                  AppSpacing.lg.verticalSpace,
                  _buildField(
                    label: 'Company Name (Optional)', controller: _companyController,
                    icon: Icons.business_outlined, hint: 'E.g. CRED Story Ltd',
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.xxl.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  user?.role == UserRole.user
                      ? 'Logged in with Google Credentials'
                      : 'Admin Profile Synchronization',
                  style: AppTextStyles.caption,
                ),
              ),
              AppSpacing.sm.horizontalSpace,
              ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r)),
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w, vertical: AppSpacing.sm.h),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.save_outlined, size: 16.w),
                    AppSpacing.sm.horizontalSpace,
                    Text('Save & Continue', style: AppTextStyles.button),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        6.verticalSpace,
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.caption,
            filled: true,
            fillColor: AppColors.background,
            contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w, vertical: AppSpacing.sm.h),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: AppSpacing.sm.w, right: AppSpacing.sm.w),
              child: Icon(icon, size: 16.w, color: AppColors.textTertiary),
            ),
            errorStyle: AppTextStyles.small.copyWith(color: AppColors.error),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
              borderSide: BorderSide(color: AppColors.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm.r),
              borderSide: BorderSide(color: AppColors.error, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
