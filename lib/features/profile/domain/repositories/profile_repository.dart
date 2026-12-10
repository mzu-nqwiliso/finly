import '../entities/profile.dart';

class UsernameTakenException implements Exception {
  const UsernameTakenException();
}

abstract interface class ProfileRepository {
  Future<Profile> getCurrentProfile();

  Future<bool> isUsernameAvailable(String username);

  Future<void> saveUsername(String username);

  Future<void> saveCurrency(String currency);

  Future<void> completeOnboarding();
}
