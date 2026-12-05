import '../entities/auth_user.dart';
import '../results/auth_result.dart';

abstract interface class AuthRepository {
  Future<AuthResult> signInWithGoogle();

  Future<AuthUser?> restoreSession();

  Stream<AuthUser?> get authStateChanges;

  Future<void> signOut();
}