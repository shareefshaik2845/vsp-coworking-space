import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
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
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0F172A),
            elevation: 0,
            title: Text(
              'Profile Setup',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
            child: Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: 600.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Top gradient indicator line
                    Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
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
      padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 24.w),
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
                    width: 72.w,
                    height: 72.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCFCE7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: const Color(0xFF16A34A),
                      size: 44.w,
                    ),
                  ),
                );
              },
            ),
            20.verticalSpace,
            Text(
              'Profile Synchronized',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
            6.verticalSpace,
            Text(
              'Your workspace profile setup is complete.',
              style: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            SizedBox(
              width: 140.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  backgroundColor: const Color(0xFFDCFCE7),
                  color: const Color(0xFF16A34A),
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
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 60.w,
                    height: 60.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: 11.w,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              16.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Step 1: Setup Workspace Profile',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    3.verticalSpace,
                    Text(
                      'Provide representative details to auto-populate legal rental invoices and QR receipts.',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: const Color(0xFF64748B),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          20.verticalSpace,
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          20.verticalSpace,
          Form(
            key: _formKey,
            child: Column(
              children: [
                if (isWide) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildField(
                          label: 'Full Legal Name',
                          controller: _nameController,
                          icon: Icons.person_outline,
                          hint: 'E.g. Kunal Shah',
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Legal name is required';
                            if (v.trim().split(' ').length < 2) return 'Please enter first and last name';
                            return null;
                          },
                        ),
                      ),
                      16.horizontalSpace,
                      Expanded(
                        child: _buildField(
                          label: 'Mobile Contact Number',
                          controller: _phoneController,
                          icon: Icons.phone_outlined,
                          hint: 'E.g. +91 99887 76655',
                          keyboardType: TextInputType.phone,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Phone number is required';
                            final clean = v.replaceAll(RegExp(r'[^0-9+]'), '');
                            if (clean.length < 10) return 'Enter a valid 10-digit number';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildField(
                          label: 'Work Email Address',
                          controller: _emailController,
                          icon: Icons.email_outlined,
                          hint: 'E.g. ceo@credstory.com',
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Email is required';
                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(v.trim())) return 'Please enter a valid email';
                            return null;
                          },
                        ),
                      ),
                      16.horizontalSpace,
                      Expanded(
                        child: _buildField(
                          label: 'Company Name (Optional)',
                          controller: _companyController,
                          icon: Icons.business_outlined,
                          hint: 'E.g. CRED Story Ltd',
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  _buildField(
                    label: 'Full Legal Name',
                    controller: _nameController,
                    icon: Icons.person_outline,
                    hint: 'E.g. Kunal Shah',
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Legal name is required';
                      if (v.trim().split(' ').length < 2) return 'Please enter first and last name';
                      return null;
                    },
                  ),
                  16.verticalSpace,
                  _buildField(
                    label: 'Mobile Contact Number',
                    controller: _phoneController,
                    icon: Icons.phone_outlined,
                    hint: 'E.g. +91 99887 76655',
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Phone number is required';
                      final clean = v.replaceAll(RegExp(r'[^0-9+]'), '');
                      if (clean.length < 10) return 'Enter a valid 10-digit number';
                      return null;
                    },
                  ),
                  16.verticalSpace,
                  _buildField(
                    label: 'Work Email Address',
                    controller: _emailController,
                    icon: Icons.email_outlined,
                    hint: 'E.g. ceo@credstory.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email is required';
                      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                      if (!emailRegex.hasMatch(v.trim())) return 'Please enter a valid email';
                      return null;
                    },
                  ),
                  16.verticalSpace,
                  _buildField(
                    label: 'Company Name (Optional)',
                    controller: _companyController,
                    icon: Icons.business_outlined,
                    hint: 'E.g. CRED Story Ltd',
                  ),
                ],
              ],
            ),
          ),
          24.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  user?.role == UserRole.user
                      ? 'Logged in with Google Credentials'
                      : 'Admin Profile Synchronization',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
              12.horizontalSpace,
              ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.save_outlined,
                      size: 16.w,
                    ),
                    8.horizontalSpace,
                    Text(
                      'Save & Continue',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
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
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        6.verticalSpace,
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(fontSize: 13.sp, color: const Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13.sp, color: const Color(0xFF94A3B8)),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 12.w, right: 8.w),
              child: Icon(icon, size: 16.w, color: const Color(0xFF94A3B8)),
            ),
            errorStyle: TextStyle(fontSize: 11.sp, color: Colors.red.shade600),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.red.shade600, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.red.shade600, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
