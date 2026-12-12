import '../../domain/repositories/auth_repository.dart';
import '../../domain/results/auth_result.dart';

final class EmailAuthActionException implements Exception {
  const EmailAuthActionException(this.message);

  final String message;
}

class EmailAuthController {
  const EmailAuthController({required this.repository});

  final AuthRepository repository;

  Future<void> requestCode(String email) {
    return _execute(
      () => repository.requestEmailOtp(email),
      fallback: 'Unable to send the verification code. Please try again.',
    );
  }

  Future<void> resendCode(String email) {
    return _execute(
      () => repository.resendEmailOtp(email),
      fallback: 'Unable to resend the verification code. Please try again.',
    );
  }

  Future<void> verifyCode({required String email, required String code}) {
    return _execute(() async {
      await repository.verifyEmailOtp(email: email, code: code);
    }, fallback: 'Unable to verify the code. Please try again.');
  }

  Future<void> _execute(
    Future<void> Function() action, {
    required String fallback,
  }) async {
    try {
      await action();
    } on EmailOtpException catch (error) {
      throw EmailAuthActionException(
        _resolveErrorMessage(error.type, fallback: fallback),
      );
    } catch (_) {
      throw EmailAuthActionException(fallback);
    }
  }

  String _resolveErrorMessage(
    EmailOtpFailureType type, {
    required String fallback,
  }) {
    return switch (type) {
      EmailOtpFailureType.invalidEmail => 'Please enter a valid email address.',

      EmailOtpFailureType.invalidCode =>
        'The verification code is incorrect or has expired.',

      EmailOtpFailureType.rateLimited =>
        'Too many attempts. Please wait before trying again.',

      EmailOtpFailureType.network =>
        'Please check your internet connection and try again.',

      EmailOtpFailureType.providerUnavailable =>
        'Email authentication is temporarily unavailable. Please try again later.',

      EmailOtpFailureType.sessionUnavailable =>
        'Unable to sign you in. Please try again.',

      EmailOtpFailureType.deliveryFailed ||
      EmailOtpFailureType.unknown => fallback,
    };
  }
}
