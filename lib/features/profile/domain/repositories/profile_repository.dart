class UsernameTakenException implements Exception {
  const UsernameTakenException();
}

abstract interface class ProfileRepository {
  Future<bool> isUsernameAvailable(String username);

  Future<void> saveUsername(String username);
}
