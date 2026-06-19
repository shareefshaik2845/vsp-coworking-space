import 'package:equatable/equatable.dart';

enum UserRole { user, superAdmin }
enum SubscriptionPlan { free, executivePass, corporateVIP }

class UserProfile extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? company;
  final String? avatar;
  final String country;
  final String city;
  final String createdAt;
  final SubscriptionPlan? subscriptionPlan;
  final String? subscriptionExpires;
  final bool isProfileComplete;

  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.email,
    required this.phone,
    this.role = UserRole.user,
    this.company,
    this.avatar,
    required this.country,
    required this.city,
    required this.createdAt,
    this.subscriptionPlan,
    this.subscriptionExpires,
    this.isProfileComplete = false,
  });

  UserProfile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? company,
    String? avatar,
    String? country,
    String? city,
    String? createdAt,
    SubscriptionPlan? subscriptionPlan,
    String? subscriptionExpires,
    bool? isProfileComplete,
  }) {
    return UserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      company: company ?? this.company,
      avatar: avatar ?? this.avatar,
      country: country ?? this.country,
      city: city ?? this.city,
      createdAt: createdAt ?? this.createdAt,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionExpires: subscriptionExpires ?? this.subscriptionExpires,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
    );
  }

  @override
  List<Object?> get props => [
    id, firstName, lastName, name, email, phone, role, company,
    avatar, country, city, createdAt, subscriptionPlan, subscriptionExpires,
    isProfileComplete,
  ];
}
