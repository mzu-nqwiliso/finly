import 'package:flutter/foundation.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/results/auth_result.dart';

enum AuthMethod { email, google, phone, signIn }

typedef AuthAction = Future<void> Function();

class AuthScreenController extends ChangeNotifier {
  AuthScreenController({
    this.repository,
    this.onEmailSignUp,
    this.onGoogleSignUp,
    this.onPhoneSignUp,
    this.onSignIn,
  });

  final AuthRepository? repository;

  final AuthAction? onEmailSignUp;
  final AuthAction? onGoogleSignUp;
  final AuthAction? onPhoneSignUp;
  final AuthAction? onSignIn;

  AuthMethod? _activeMethod;
  AuthResult? _result;
  bool _disposed = false;

  AuthMethod? get activeMethod => _activeMethod;

  AuthResult? get result => _result;

  bool get isLoading => _activeMethod != null;

  Future<void> run(AuthMethod method) async {
    if (_disposed || isLoading) return;

    final action = switch (method) {
      AuthMethod.email => onEmailSignUp,
      AuthMethod.google => onGoogleSignUp,
      AuthMethod.phone => onPhoneSignUp,
      AuthMethod.signIn => onSignIn,
    };

    final useRepository =
        method == AuthMethod.google && repository != null;

    if (!useRepository && action == null) return;

    _activeMethod = method;
    _result = null;
    _notify();

    try {
      if (useRepository) {
        final result = await repository!.signInWithGoogle();

        if (!_disposed) {
          _result = result;
        }
      } else if (action != null) {
        await action();
      }
    } catch (_) {
      if (!_disposed) {
        _result = const AuthFailure(
          type: AuthFailureType.unknown,
        );
      }
    } finally {
      if (!_disposed) {
        _activeMethod = null;
        _notify();
      }
    }
  }

  AuthResult? consumeResult() {
    final result = _result;
    _result = null;
    return result;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}