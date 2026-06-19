import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../features/authentication/presentation/pages/auth_flow_page.dart';
import '../../features/authentication/presentation/pages/splash_page.dart';
import '../../features/authentication/presentation/pages/onboarding_page.dart';
import '../../features/authentication/presentation/pages/auth_choice_page.dart';
import '../../features/authentication/presentation/pages/register_page.dart';
import '../../features/authentication/presentation/pages/otp_page.dart';
import '../../features/authentication/presentation/pages/profile_complete_page.dart';
import '../../features/dashboard/presentation/pages/app_shell_page.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/dashboard/presentation/pages/user_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/profile/presentation/pages/profile_setup_page.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/auth',
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: RouteNames.authChoice,
        name: 'authChoice',
        builder: (context, state) => const AuthChoicePage(),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteNames.otp,
        name: 'otp',
        builder: (context, state) => const OtpPage(),
      ),
      GoRoute(
        path: RouteNames.profileComplete,
        name: 'profileComplete',
        builder: (context, state) => const ProfileCompletePage(),
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (context, state) => const AuthFlowPage(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShellPage(child: child),
        routes: [
          GoRoute(
            path: RouteNames.catalog,
            name: 'catalog',
            builder: (context, state) => const CatalogPage(),
          ),
          GoRoute(
            path: RouteNames.userDashboard,
            name: 'userDashboard',
            builder: (context, state) => UserDashboardPage(initialTab: state.extra as String? ?? 'bookings'),
          ),
          GoRoute(
            path: RouteNames.adminDashboard,
            name: 'adminDashboard',
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const CatalogPage(),
          ),
          GoRoute(
            path: '/favorites',
            name: 'favorites',
            builder: (context, state) => UserDashboardPage(initialTab: 'favorites'),
          ),
          GoRoute(
            path: RouteNames.profileSetup,
            name: 'profileSetup',
            builder: (context, state) => const ProfileSetupPage(),
          ),
        ],
      ),
    ],
  );
}
