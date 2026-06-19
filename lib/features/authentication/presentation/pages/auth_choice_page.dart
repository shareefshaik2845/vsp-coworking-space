import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';

class AuthChoicePage extends StatelessWidget {
  const AuthChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF0F172A),
        child: Center(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            constraints: BoxConstraints(maxWidth: 380.w),
            decoration: BoxDecoration(
              color: const Color(0xFF020617),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1B4B).withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(50.r),
                      border: Border.all(
                        color: const Color(0xFF3730A3).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'SECURE AUTHORIZATION',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF818CF8),
                        fontFamily: 'monospace',
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    'VSP Global Portal Login',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  8.verticalSpace,
                  Text(
                    'Access verified coworking and property listings.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  _SocialButton(
                    icon: Icons.g_mobiledata_rounded,
                    iconColor: const Color(0xFFF87171),
                    label: 'Sign In with Google ID',
                    onTap: () {
                      context.read<AuthBloc>().add(const AuthLoginWithGoogle());
                    },
                  ),
                  12.verticalSpace,
                  _SocialButton(
                    icon: Icons.apple_rounded,
                    iconColor: const Color(0xFFC7D2FE),
                    label: 'Apple Secure Keychain',
                    onTap: () {
                      context.read<AuthBloc>().add(const AuthLoginWithApple());
                    },
                  ),
                  16.verticalSpace,
                  Row(
                    children: [
                      Expanded(child: Divider(color: const Color(0xFF1E293B))),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Text(
                          'Or Register Email',
                          style: TextStyle(
                            fontSize: 9.sp,
                            color: const Color(0xFF64748B),
                            letterSpacing: 2,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: const Color(0xFF1E293B))),
                    ],
                  ),
                  16.verticalSpace,
                  SizedBox(
                    width: double.infinity,
                    height: 44.h,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<AuthBloc>().add(const AuthGoToRegister());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFF4F46E5).withValues(alpha: 0.15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.email_outlined, size: 14.w),
                          8.horizontalSpace,
                          Text(
                            'Create Workspace Account',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    'Protecting system roles: Super Admin & General Users only',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: const Color(0xFF64748B),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44.h,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFF1E293B)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.w, color: iconColor),
            8.horizontalSpace,
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
