import '../results/auth_result.dart';

abstract interface class AuthRepository {
  Future<AuthResult> signInWithGoogle();
}