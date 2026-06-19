import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/routes/route_names.dart';
import '../../../authentication/domain/entities/user_profile.dart';
import '../bloc/auth_bloc.dart';
import 'splash_page.dart';
import 'onboarding_page.dart';
import 'auth_choice_page.dart';
import 'register_page.dart';
import 'otp_page.dart';
import 'profile_complete_page.dart';

class AuthFlowPage extends StatelessWidget {
  const AuthFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          if (state.user?.role == UserRole.superAdmin) {
            context.go(RouteNames.adminDashboard);
          } else {
            context.go(RouteNames.catalog);
          }
        }
      },
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeInOut,
          switchOutCurve: Curves.easeInOut,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                child: child,
              ),
            );
          },
          child: _pageForStage(state.stage),
        );
      },
    );
  }

  Widget _pageForStage(AuthStage stage) {
    switch (stage) {
      case AuthStage.splash:
        return const SplashPage(key: ValueKey('splash'));
      case AuthStage.onboarding:
        return const OnboardingPage(key: ValueKey('onboarding'));
      case AuthStage.authChoice:
        return const AuthChoicePage(key: ValueKey('authChoice'));
      case AuthStage.register:
        return const RegisterPage(key: ValueKey('register'));
      case AuthStage.otp:
        return const OtpPage(key: ValueKey('otp'));
      case AuthStage.profileComplete:
        return const ProfileCompletePage(key: ValueKey('profileComplete'));
    }
  }
}
