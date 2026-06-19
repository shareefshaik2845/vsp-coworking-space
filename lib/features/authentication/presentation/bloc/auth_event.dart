part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthSplashComplete extends AuthEvent {
  const AuthSplashComplete();
}

class AuthSkipOnboarding extends AuthEvent {
  const AuthSkipOnboarding();
}

class AuthCompleteOnboarding extends AuthEvent {
  const AuthCompleteOnboarding();
}

class AuthGoToRegister extends AuthEvent {
  const AuthGoToRegister();
}

class AuthLoginWithGoogle extends AuthEvent {
  const AuthLoginWithGoogle();
}

class AuthLoginWithApple extends AuthEvent {
  const AuthLoginWithApple();
}

class AuthRegister extends AuthEvent {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String password;
  final String confirmPassword;
  final String country;
  final String city;
  final String? company;
  final String? avatar;

  const AuthRegister({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.password,
    required this.confirmPassword,
    required this.country,
    required this.city,
    this.company,
    this.avatar,
  });

  @override
  List<Object?> get props => [
    firstName, lastName, email, phone, password, confirmPassword,
    country, city, company, avatar,
  ];
}

class AuthVerifyOtp extends AuthEvent {
  final String otp;
  const AuthVerifyOtp({required this.otp});

  @override
  List<Object?> get props => [otp];
}

class AuthResendOtp extends AuthEvent {
  const AuthResendOtp();
}

class AuthComplete extends AuthEvent {
  const AuthComplete();
}

class AuthLogout extends AuthEvent {
  const AuthLogout();
}

class AuthSwitchRole extends AuthEvent {
  const AuthSwitchRole();
}

class AuthUpdateProfile extends AuthEvent {
  final UserProfile profile;

  const AuthUpdateProfile({required this.profile});

  @override
  List<Object?> get props => [profile];
}
