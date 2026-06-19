part of 'auth_bloc.dart';

enum AuthStage { splash, onboarding, authChoice, register, otp, profileComplete }

class AuthState extends Equatable {
  final AuthStage stage;
  final UserProfile? user;
  final bool isAuthenticated;
  final String? error;
  final DateTime? otpResendAt;

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String country;
  final String city;
  final String? company;
  final String? avatar;

  const AuthState({
    this.stage = AuthStage.splash,
    this.user,
    this.isAuthenticated = false,
    this.error,
    this.otpResendAt,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.phone = '',
    this.country = 'India',
    this.city = '',
    this.company,
    this.avatar,
  });

  AuthState copyWith({
    AuthStage? stage,
    UserProfile? user,
    bool? isAuthenticated,
    String? error,
    DateTime? otpResendAt,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? country,
    String? city,
    String? company,
    String? avatar,
  }) {
    return AuthState(
      stage: stage ?? this.stage,
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      error: error,
      otpResendAt: otpResendAt ?? this.otpResendAt,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      country: country ?? this.country,
      city: city ?? this.city,
      company: company ?? this.company,
      avatar: avatar ?? this.avatar,
    );
  }

  @override
  List<Object?> get props => [
    stage, user, isAuthenticated, error, otpResendAt,
    firstName, lastName, email, phone, country, city, company, avatar,
  ];
}
