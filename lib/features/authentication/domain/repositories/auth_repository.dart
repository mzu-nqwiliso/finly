import '../entities/auth_user.dart';
import '../results/auth_result.dart';

abstract interface class AuthRepository {
  Future<AuthResult> signInWithGoogle();

  Future<AuthUser> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> requestEmailOtp(String email);

  Future<void> resendEmailOtp(String email);

  Future<AuthUser> verifyEmailOtp({
    required String email,
    required String code,
  });

  Future<AuthUser?> restoreSession();

  Stream<AuthUser?> get authStateChanges;

  Future<void> signOut();
}
