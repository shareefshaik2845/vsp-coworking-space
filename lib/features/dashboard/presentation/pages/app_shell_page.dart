import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/bottom_nav_widget.dart';
import '../../../../core/widgets/role_switcher_widget.dart';
import '../../../../core/routes/route_names.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/domain/entities/user_profile.dart';

class AppShellPage extends StatelessWidget {
  final Widget child;

  const AppShellPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final isAdmin = user?.role == UserRole.superAdmin;
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _getCurrentIndex(location);

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
        previous.user?.role != current.user?.role ||
        previous.isAuthenticated != current.isAuthenticated,
      listener: (context, state) {
        if (!state.isAuthenticated) {
          context.go('/auth');
          return;
        }
        if (state.user?.role == UserRole.superAdmin) {
          context.go(RouteNames.adminDashboard);
        } else {
          context.go(RouteNames.catalog);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            const RoleSwitcherWidget(),
            Expanded(child: child),
          ],
        ),
        bottomNavigationBar: isAdmin
            ? null
            : BottomNavWidget(
                currentIndex: currentIndex,
                onTap: (index) => _onNavTap(context, index),
                items: const [
                  BottomNavItem(
                    icon: Icons.explore_outlined,
                    activeIcon: Icons.explore_rounded,
                    label: 'Explore',
                    route: '/catalog',
                  ),
                  BottomNavItem(
                    icon: Icons.dashboard_outlined,
                    activeIcon: Icons.dashboard_rounded,
                    label: 'Spaces',
                    route: '/dashboard',
                  ),
                  BottomNavItem(
                    icon: Icons.favorite_outline_rounded,
                    activeIcon: Icons.favorite_rounded,
                    label: 'Favorites',
                    route: '/favorites',
                  ),
                  BottomNavItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profile',
                    route: '/profile-setup',
                  ),
                ],
              ),
      ),
    );
  }

  int _getCurrentIndex(String location) {
    if (location.startsWith('/catalog') || location == '/home' || location == '/') return 0;
    if (location.startsWith('/dashboard') || location.startsWith('/user')) return 1;
    if (location.startsWith('/favorites')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  void _onNavTap(BuildContext context, int index) {
    switch (index) {
      case 0: context.go(RouteNames.catalog); break;
      case 1: context.go(RouteNames.userDashboard, extra: 'bookings'); break;
      case 2: context.go(RouteNames.userDashboard, extra: 'favorites'); break;
      case 3: context.go('/profile-setup'); break;
    }
  }
}
