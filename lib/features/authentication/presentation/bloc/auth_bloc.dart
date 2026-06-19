import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState()) {
    on<AuthSplashComplete>(_onSplashComplete);
    on<AuthSkipOnboarding>(_onSkipOnboarding);
    on<AuthCompleteOnboarding>(_onCompleteOnboarding);
    on<AuthGoToRegister>(_onGoToRegister);
    on<AuthLoginWithGoogle>(_onLoginWithGoogle);
    on<AuthLoginWithApple>(_onLoginWithApple);
    on<AuthRegister>(_onRegister);
    on<AuthVerifyOtp>(_onVerifyOtp);
    on<AuthResendOtp>(_onResendOtp);
    on<AuthComplete>(_onAuthComplete);
    on<AuthLogout>(_onLogout);
    on<AuthSwitchRole>(_onSwitchRole);
    on<AuthUpdateProfile>(_onUpdateProfile);
  }

  void _onSplashComplete(AuthSplashComplete event, Emitter<AuthState> emit) {
    emit(state.copyWith(stage: AuthStage.onboarding));
  }

  void _onSkipOnboarding(AuthSkipOnboarding event, Emitter<AuthState> emit) {
    emit(state.copyWith(stage: AuthStage.authChoice));
  }

  void _onCompleteOnboarding(AuthCompleteOnboarding event, Emitter<AuthState> emit) {
    emit(state.copyWith(stage: AuthStage.authChoice));
  }

  void _onGoToRegister(AuthGoToRegister event, Emitter<AuthState> emit) {
    emit(state.copyWith(stage: AuthStage.register));
  }

  void _onLoginWithGoogle(AuthLoginWithGoogle event, Emitter<AuthState> emit) {
    final user = _authRepository.loginWithGoogle();
    emit(state.copyWith(
      stage: AuthStage.profileComplete,
      user: user,
    ));
  }

  void _onLoginWithApple(AuthLoginWithApple event, Emitter<AuthState> emit) {
    final user = _authRepository.loginWithApple();
    emit(state.copyWith(
      stage: AuthStage.profileComplete,
      user: user,
    ));
  }

  void _onRegister(AuthRegister event, Emitter<AuthState> emit) {
    if (event.password != event.confirmPassword) {
      emit(state.copyWith(error: 'Passwords do not match'));
      return;
    }
    emit(state.copyWith(
      stage: AuthStage.otp,
      firstName: event.firstName,
      lastName: event.lastName,
      email: event.email,
      phone: event.phone,
      country: event.country,
      city: event.city,
      company: event.company,
      avatar: event.avatar,
    ));
  }

  void _onVerifyOtp(AuthVerifyOtp event, Emitter<AuthState> emit) {
    if (event.otp.length < 4) {
      emit(state.copyWith(error: 'Please enter complete OTP'));
      return;
    }
    final user = UserProfile(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      firstName: state.firstName,
      lastName: state.lastName,
      name: '${state.firstName} ${state.lastName}',
      email: state.email,
      phone: state.phone,
      role: UserRole.user,
      company: state.company,
      avatar: state.avatar ?? 'https://api.dicebear.com/7.x/avataaars/svg?seed=${state.firstName}',
      country: state.country,
      city: state.city,
      createdAt: DateTime.now().toIso8601String(),
    );
    _authRepository.registerUser(user);
    emit(state.copyWith(
      stage: AuthStage.profileComplete,
      user: user,
    ));
  }

  void _onResendOtp(AuthResendOtp event, Emitter<AuthState> emit) {
    emit(state.copyWith(
      otpResendAt: DateTime.now(),
      error: null,
    ));
  }

  void _onAuthComplete(AuthComplete event, Emitter<AuthState> emit) {
    emit(state.copyWith(isAuthenticated: true));
  }

  void _onLogout(AuthLogout event, Emitter<AuthState> emit) {
    _authRepository.logout();
    emit(const AuthState());
  }

  void _onSwitchRole(AuthSwitchRole event, Emitter<AuthState> emit) {
    final newRole = state.user?.role == UserRole.superAdmin
        ? UserRole.user
        : UserRole.superAdmin;
    _authRepository.switchRole(newRole);
    emit(state.copyWith(
      user: state.user?.copyWith(role: newRole),
    ));
  }

  void _onUpdateProfile(AuthUpdateProfile event, Emitter<AuthState> emit) {
    _authRepository.updateProfile(event.profile);
    emit(state.copyWith(user: event.profile));
  }
}
