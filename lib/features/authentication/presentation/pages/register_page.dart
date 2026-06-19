import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/utils/location_utils.dart';
import '../bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController(text: 'Kunal');
  final _lastNameController = TextEditingController(text: 'Shah');
  final _phoneController = TextEditingController(text: '+91 99887 76655');
  final _emailController = TextEditingController(text: 'kunal@credstory.com');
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
    'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?auto=format&fit=crop&w=150&h=150&q=80',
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
      _showError('Kindly accept the licensing terms and provisions to proceed.');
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
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFDC2626),
      ),
    );
  }

  InputDecoration _inputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFF0F172A),
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF1E293B)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF1E293B)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
      ),
      hintStyle: TextStyle(fontSize: 12.sp, color: const Color(0xFF475569)),
      counterText: '',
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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF0F172A),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
            child: Container(
              constraints: BoxConstraints(maxWidth: 500.w),
              decoration: BoxDecoration(
                color: const Color(0xFF020617),
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Form(
                key: _formKey,
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Create VSP User Account',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  'Complete standard KYC registration parameters.',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              context.read<AuthBloc>().add(const AuthSkipOnboarding());
                            },
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 14.w,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ],
                      ),
                      20.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: _buildLabel('First Name'),
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: _buildLabel('Last Name'),
                          ),
                        ],
                      ),
                      4.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                              decoration: _inputDec('Kunal'),
                              textInputAction: TextInputAction.next,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                              decoration: _inputDec('Shah'),
                              textInputAction: TextInputAction.next,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      _buildLabel('Mobile Number (+OTP)'),
                      4.verticalSpace,
                      TextFormField(
                        controller: _phoneController,
                        style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                        decoration: _inputDec('+91 99887 76655'),
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      16.verticalSpace,
                      _buildLabel('Email Address'),
                      4.verticalSpace,
                      TextFormField(
                        controller: _emailController,
                        style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                        decoration: _inputDec('ceo@credstory.com'),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          if (!v.contains('@')) return 'Invalid email';
                          return null;
                        },
                      ),
                      16.verticalSpace,
                      Row(
                        children: [
                          Expanded(child: _buildLabel('Password')),
                          12.horizontalSpace,
                          Expanded(child: _buildLabel('Confirm Password')),
                        ],
                      ),
                      4.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _passwordController,
                              style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                              decoration: _inputDec('••••••••').copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                    size: 16.w,
                                    color: const Color(0xFF64748B),
                                  ),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              validator: (v) => v == null || v.length < 6 ? 'Min 6 chars' : null,
                            ),
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: TextFormField(
                              controller: _confirmPasswordController,
                              style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                              decoration: _inputDec('••••••••').copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                                    size: 16.w,
                                    color: const Color(0xFF64748B),
                                  ),
                                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                ),
                              ),
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.next,
                              validator: (v) {
                                if (v != _passwordController.text) return 'Passwords do not match';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Row(
                        children: [
                          Expanded(child: _buildLabel('Country')),
                          12.horizontalSpace,
                          Expanded(child: _buildLabel('City')),
                        ],
                      ),
                      4.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedCountry,
                              dropdownColor: const Color(0xFF0F172A),
                              style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                              decoration: _inputDec('').copyWith(
                                suffixIcon: Icon(Icons.keyboard_arrow_down, color: const Color(0xFF64748B), size: 20.w),
                              ),
                              items: LocationUtils.getCountries().map((c) {
                                return DropdownMenuItem(
                                  value: c,
                                  child: Text(c, style: TextStyle(fontSize: 12.sp)),
                                );
                              }).toList(),
                              onChanged: (v) => setState(() => _selectedCountry = v!),
                            ),
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: TextFormField(
                              controller: _cityController,
                              style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                              decoration: _inputDec('Hyderabad'),
                              textInputAction: TextInputAction.next,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      _buildLabel('Company Name (Optional)'),
                      4.verticalSpace,
                      TextFormField(
                        controller: _companyController,
                        style: TextStyle(fontSize: 12.sp, color: const Color(0xFFF1F5F9)),
                        decoration: _inputDec('CRED Story Ltd'),
                        textInputAction: TextInputAction.done,
                      ),
                      16.verticalSpace,
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: const Color(0xFF1E293B)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF1E293B)),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: CachedNetworkImage(
                                imageUrl: _avatars[_avatarIndex],
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Icon(
                                  Icons.person,
                                  size: 20.w,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mock Profile Image',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF94A3B8),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _avatarIndex = (_avatarIndex + 1) % _avatars.length;
                                      });
                                    },
                                    child: Row(
                                      children: [
                                        Icon(Icons.image_outlined, size: 11.w, color: const Color(0xFF818CF8)),
                                        4.horizontalSpace,
                                        Text(
                                          'Cycle Avatar',
                                          style: TextStyle(
                                            fontSize: 9.sp,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF818CF8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      16.verticalSpace,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: Checkbox(
                              value: _acceptedTerms,
                              onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                              fillColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return const Color(0xFF6366F1);
                                }
                                return Colors.transparent;
                              }),
                              side: const BorderSide(color: Color(0xFF475569)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2.r),
                              ),
                            ),
                          ),
                          8.horizontalSpace,
                          Expanded(
                            child: Text(
                              'I accept and certify the terms & conditions of the VSP Coworking Hub and financial legal provisions.',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: const Color(0xFF94A3B8),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      20.verticalSpace,
                      SizedBox(
                        width: double.infinity,
                        height: 44.h,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4F46E5),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: const Color(0xFF4F46E5).withValues(alpha: 0.15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: _isSubmitting
                              ? SizedBox(
                                  width: 16.w,
                                  height: 16.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Step 5: Generate Smart Mobile OTP',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF94A3B8),
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
