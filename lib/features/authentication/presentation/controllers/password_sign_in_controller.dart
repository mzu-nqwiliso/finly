import 'package:flutter/foundation.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/results/auth_result.dart';

class PasswordSignInController extends ChangeNotifier {
  PasswordSignInController({required this.repository});

  final AuthRepository repository;

  bool _isLoading = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn({required String email, required String password}) async {
    if (_disposed || _isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.signInWithPassword(email: email, password: password);
      // The existing session controller handles successful authentication.
      return true;
    } on PasswordSignInException catch (error) {
      if (!_disposed) {
        _errorMessage = _resolveErrorMessage(error.type);
      }
      return false;
    } catch (_) {
      if (!_disposed) {
        _errorMessage = 'Something went wrong. Please try again.';
      }
      return false;
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void clearError() {
    if (_disposed || _isLoading || _errorMessage == null) return;

    _errorMessage = null;
    notifyListeners();
  }

  String _resolveErrorMessage(PasswordSignInFailureType type) {
    return switch (type) {
      PasswordSignInFailureType.invalidEmail => 'Enter a valid email address.',
      PasswordSignInFailureType.invalidCredentials =>
        'Your email or password is incorrect.',
      PasswordSignInFailureType.rateLimited =>
        'Too many sign in attempts. Please try again later.',
      PasswordSignInFailureType.network =>
        'Check your internet connection and try again.',
      PasswordSignInFailureType.providerUnavailable =>
        'Email sign in is temporarily unavailable. Please try again later.',
      PasswordSignInFailureType.sessionUnavailable =>
        'Unable to sign you in. Please try again.',
      PasswordSignInFailureType.unknown =>
        'Something went wrong. Please try again.',
    };
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
