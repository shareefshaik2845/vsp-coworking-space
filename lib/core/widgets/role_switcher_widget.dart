import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
            color: AppColors.textPrimary,
            border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.1))),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56.h,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildStatusIndicator(isAdmin),
                    SizedBox(width: 14.w),
                    _buildBrandTitle(),
                    SizedBox(width: 20.w),
                    _buildModeBadge(),
                    SizedBox(width: 20.w),
                    _buildRoleToggle(context, 'User Console', Icons.person_outline_rounded, !isAdmin, AppColors.primary, () {
                      if (isAdmin) context.read<AuthBloc>().add(const AuthSwitchRole());
                    }),
                    SizedBox(width: 8.w),
                    _buildRoleToggle(context, 'Admin Panel', Icons.shield_outlined, isAdmin, const Color(0xFFE11D48), () {
                      if (!isAdmin) context.read<AuthBloc>().add(const AuthSwitchRole());
                    }),
                    SizedBox(width: 16.w),
                    _buildUserInfo(user, isAdmin),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusIndicator(bool isAdmin) {
    return Container(
      width: 8.w,
      height: 8.w,
      decoration: BoxDecoration(
        color: isAdmin ? const Color(0xFFE11D48) : AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (isAdmin ? const Color(0xFFE11D48) : AppColors.primary).withValues(alpha: 0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildBrandTitle() {
    return Text(
      'VSP Coworking Hub',
      style: AppTextStyles.body.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildModeBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.2)),
      ),
      child: Text(
        'Studio Mode • Fully Integrated Simulation',
        style: AppTextStyles.caption.copyWith(
          fontSize: 10.sp,
          color: AppColors.textHint,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildRoleToggle(
    BuildContext context,
    String label,
    IconData icon,
    bool isActive,
    Color activeColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isActive ? activeColor : AppColors.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isActive ? activeColor.withValues(alpha: 0.5) : AppColors.border.withValues(alpha: 0.2),
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.w, color: isActive ? Colors.white : AppColors.textHint),
            SizedBox(width: 6.w),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(UserProfile? user, bool isAdmin) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.15)),
      ),
      child: Text(
        '${user?.name ?? 'Guest'} · ${isAdmin ? 'Admin' : 'User'}',
        style: AppTextStyles.caption.copyWith(
          fontSize: 10.sp,
          color: AppColors.textHint,
          fontWeight: FontWeight.w500,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}