import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  UserProfile? _currentUser;

  @override
  bool get isAuthenticated => _currentUser != null;

  @override
  UserProfile? getCurrentUser() => _currentUser;

  @override
  UserProfile registerUser(UserProfile profile) {
    _currentUser = profile;
    return profile;
  }

  @override
  UserProfile loginWithGoogle() {
    _currentUser = UserProfile(
      id: 'user_google_001',
      firstName: 'Shaik',
      lastName: 'Shareef',
      name: 'Shaik Shareef',
      email: 'shareefshaik2845@gmail.com',
      phone: '8106384830',
      role: UserRole.user,
      country: 'India',
      city: 'Mumbai',
      avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Shaik',
      createdAt: DateTime.now().toIso8601String(),
    );
    return _currentUser!;
  }

  @override
  UserProfile loginWithApple() {
    _currentUser = UserProfile(
      id: 'user_apple_001',
      firstName: 'Aditya',
      lastName: 'Vikram',
      name: 'Aditya Vikram',
      email: 'aditya.vikram@icloud.com',
      phone: '+91-9876543300',
      role: UserRole.user,
      country: 'India',
      city: 'Bengaluru',
      avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Aditya',
      createdAt: DateTime.now().toIso8601String(),
    );
    return _currentUser!;
  }

  @override
  void logout() {
    _currentUser = null;
  }

  @override
  UserProfile updateProfile(UserProfile profile) {
    _currentUser = profile;
    return profile;
  }

  @override
  void switchRole(UserRole role) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(role: role);
    }
  }
}
