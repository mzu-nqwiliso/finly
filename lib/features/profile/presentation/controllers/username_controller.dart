import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/profile_repository.dart';

enum UsernameStatus {
  initial,
  invalid,
  checking,
  available,
  unavailable,
  error,
}

class UsernameController extends ChangeNotifier {
UsernameController({
  required this.repository,
  String? initialUsername,
}) {
  if (initialUsername != null &&
      _usernamePattern.hasMatch(initialUsername)) {
    _username = initialUsername;
    _status = UsernameStatus.available;
  }
}

  final ProfileRepository repository;

  static final RegExp _usernamePattern = RegExp(r'^[a-z0-9_]{3,30}$');

  Timer? _debounce;

  String _username = '';
  String? _errorMessage;
  bool _showInvalidMessage = false;

  UsernameStatus _status = UsernameStatus.initial;

  bool _isSaving = false;
  bool _disposed = false;

  int _requestId = 0;

  UsernameStatus get status => _status;

  bool get isSaving => _isSaving;

  bool get hasInput => _username.isNotEmpty;

  bool get canContinue => _status == UsernameStatus.available && !_isSaving;

  String? get message => switch (_status) {
    UsernameStatus.initial => null,
    UsernameStatus.invalid =>
      _showInvalidMessage
          ? 'Use 3 to 30 lowercase letters, numbers or underscores.'
          : null,
    UsernameStatus.checking => 'Checking username availability...',
    UsernameStatus.available => 'Username is acceptable',
    UsernameStatus.unavailable => 'This username is already taken.',
    UsernameStatus.error => _errorMessage,
  };

  bool get hasError =>
      _status == UsernameStatus.unavailable ||
      _status == UsernameStatus.error ||
      (_status == UsernameStatus.invalid && _showInvalidMessage);

  void onUsernameChanged(String value) {
    if (_disposed) return;

    _debounce?.cancel();

    _username = value;
    _errorMessage = null;
    _showInvalidMessage = false;

    final requestId = ++_requestId;

    if (value.isEmpty) {
      _status = UsernameStatus.initial;
      _notify();
      return;
    }

    if (!_usernamePattern.hasMatch(value)) {
      _status = UsernameStatus.invalid;
      _notify();
      return;
    }

    _status = UsernameStatus.checking;
    _notify();

    _debounce = Timer(
      const Duration(seconds: 1),
      () => _checkAvailability(value, requestId),
    );
  }

  Future<void> _checkAvailability(String username, int requestId) async {
    try {
      final available = await repository.isUsernameAvailable(username);

      if (_disposed || requestId != _requestId) return;

      _status = available
          ? UsernameStatus.available
          : UsernameStatus.unavailable;
    } catch (_) {
      if (_disposed || requestId != _requestId) return;

      _status = UsernameStatus.error;
      _errorMessage = 'Unable to check username. Please try again.';
    }

    _notify();
  }

  Future<bool> saveUsername() async {
    if (_disposed) return false;

    if (!canContinue) {
      if (_status == UsernameStatus.invalid) {
        _showInvalidMessage = true;
        _notify();
      }

      return false;
    }

    final username = _username;

    _isSaving = true;
    _notify();

    try {
      await repository.saveUsername(username);

      return !_disposed;
    } on UsernameTakenException {
      if (!_disposed && _username == username) {
        _status = UsernameStatus.unavailable;
      }

      return false;
    } catch (_) {
      if (!_disposed && _username == username) {
        _status = UsernameStatus.error;
        _errorMessage = 'Unable to save username. Please try again.';
      }

      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  void retry() {
    if (_isSaving) return;

    onUsernameChanged(_username);
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
