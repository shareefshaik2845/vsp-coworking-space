import '../../domain/entities/user_profile.dart';

abstract class AuthRepository {
  bool get isAuthenticated;
  UserProfile? getCurrentUser();
  UserProfile registerUser(UserProfile profile);
  UserProfile loginWithGoogle();
  UserProfile loginWithApple();
  void logout();
  UserProfile updateProfile(UserProfile profile);
  void switchRole(UserRole role);
}
