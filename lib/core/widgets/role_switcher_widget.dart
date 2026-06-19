import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/authentication/domain/entities/user_profile.dart';

class RoleSwitcherWidget extends StatelessWidget {
  const RoleSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.user;
        final isAdmin = user?.role == UserRole.superAdmin;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 52.h,
              child: Row(
                children: [
                  SizedBox(width: 16.w),
                  Container(
                    width: 28.w,
                    height: 28.w,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.gradientStart, AppColors.gradientEnd],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(Icons.dashboard_rounded, size: 16.w, color: Colors.white),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'VSP CoSpace',
                    style: AppTextStyles.subtitle.copyWith(fontSize: 15.sp),
                  ),
                  const Spacer(),
                  if (user != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildRoleChip(
                          'User',
                          Icons.person_outline_rounded,
                          !isAdmin,
                          AppColors.primary,
                          () {
                            if (isAdmin) context.read<AuthBloc>().add(const AuthSwitchRole());
                          },
                        ),
                        SizedBox(width: 6.w),
                        _buildRoleChip(
                          'Admin',
                          Icons.shield_outlined,
                          isAdmin,
                          AppColors.accent,
                          () {
                            if (!isAdmin) context.read<AuthBloc>().add(const AuthSwitchRole());
                          },
                        ),
                      ],
                    ),
                  SizedBox(width: 8.w),
                  _buildLogoutButton(context),
                  SizedBox(width: 16.w),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleChip(
    String label,
    IconData icon,
    bool isActive,
    Color activeColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isActive ? activeColor.withValues(alpha: 0.3) : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.w, color: isActive ? activeColor : AppColors.textTertiary),
            SizedBox(width: 4.w),
            Text(
              label,
              style: AppTextStyles.small.copyWith(
                color: isActive ? activeColor : AppColors.textTertiary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<AuthBloc>().add(const AuthLogout());
        context.go('/auth');
      },
      child: Tooltip(
        message: 'Sign Out',
        child: Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(
            Icons.logout_rounded,
            size: 16.w,
            color: AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}
