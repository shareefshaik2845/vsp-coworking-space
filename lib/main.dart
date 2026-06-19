import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/authentication/domain/repositories/auth_repository.dart';
import 'features/authentication/data/repositories/mock_auth_repository.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/catalog/domain/repositories/catalog_repository.dart';
import 'features/catalog/data/repositories/mock_catalog_repository.dart';
import 'features/catalog/presentation/bloc/catalog_bloc.dart';
import 'features/booking/domain/repositories/booking_repository.dart';
import 'features/booking/data/repositories/mock_booking_repository.dart';
import 'features/booking/presentation/bloc/booking_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VspCoworkingApp());
}

class VspCoworkingApp extends StatelessWidget {
  const VspCoworkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => MockAuthRepository()),
        RepositoryProvider<CatalogRepository>(create: (_) => MockCatalogRepository()),
        RepositoryProvider<BookingRepository>(create: (_) => MockBookingRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider<CatalogBloc>(
            create: (context) => CatalogBloc(
              repository: context.read<CatalogRepository>(),
            ),
          ),
          BlocProvider<BookingBloc>(
            create: (context) => BookingBloc(
              bookingRepository: context.read<BookingRepository>(),
            )..add(const BookingLoadAll()),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp.router(
              title: 'VSP CoSpace',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              themeMode: ThemeMode.light,
              routerConfig: AppRouter.router,
            );
          },
        ),
      ),
    );
  }
}
