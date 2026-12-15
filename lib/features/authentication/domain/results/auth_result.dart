import '../entities/auth_user.dart';

enum AuthFailureType {
  network,
  configuration,
  invalidCredentials,
  sessionUnavailable,
  providerUnavailable,
  unknown,
}

sealed class AuthResult {
  const AuthResult();
}

final class AuthSuccess extends AuthResult {
  const AuthSuccess(this.user);

  final AuthUser user;
}

final class AuthCancelled extends AuthResult {
  const AuthCancelled();
}

final class AuthFailure extends AuthResult {
  const AuthFailure({required this.type});

  final AuthFailureType type;
}

enum EmailOtpFailureType {
  invalidEmail,
  invalidCode,
  rateLimited,
  network,
  providerUnavailable,
  deliveryFailed,
  sessionUnavailable,
  unknown,
}

final class EmailOtpException implements Exception {
  const EmailOtpException({required this.type});

  final EmailOtpFailureType type;
}

enum PasswordSignInFailureType {
  invalidEmail,
  invalidCredentials,
  rateLimited,
  network,
  providerUnavailable,
  sessionUnavailable,
  unknown,
}

final class PasswordSignInException implements Exception {
  const PasswordSignInException({required this.type});

  final PasswordSignInFailureType type;
}
