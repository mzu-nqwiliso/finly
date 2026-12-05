import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../states/auth_session_state.dart';

class AuthSessionController extends ChangeNotifier {
  AuthSessionController({
    required this.authRepository,
    required this.profileRepository,
  });

  final AuthRepository authRepository;
  final ProfileRepository profileRepository;

  StreamSubscription<AuthUser?>? _authSubscription;

  AuthSessionState _state = AuthSessionState.initializing;

  AuthUser? _user;
  Profile? _profile;
  String? _errorMessage;

  bool _isRestoring = false;
  bool _disposed = false;

  int _requestId = 0;

  AuthSessionState get state => _state;

  AuthUser? get user => _user;

  Profile? get profile => _profile;

  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _user != null;

  bool get isOnboardingCompleted => _state == AuthSessionState.authenticated;

  Future<void> initialize() async {
    if (_disposed || _isRestoring) return;

    _isRestoring = true;

    final requestId = ++_requestId;

    _user = null;
    _profile = null;

    _setState(AuthSessionState.initializing);

    try {
      await _authSubscription?.cancel();
      _authSubscription = null;

      final user = await authRepository.restoreSession();

      if (!_isCurrentRequest(requestId)) return;

      _isRestoring = false;

      final profileRequest = _handleAuthChange(
        user,
        forceRefresh: true,
        isInitialRestore: true,
      );

      _listenToAuthChanges();

      await profileRequest;
    } catch (_) {
      if (!_isCurrentRequest(requestId)) return;

      _setError('Unable to restore your session. Please try again.');
    } finally {
      _isRestoring = false;
    }
  }

  void _listenToAuthChanges() {
    if (_disposed || _authSubscription != null) return;

    _authSubscription = authRepository.authStateChanges.listen(
      (user) {
        unawaited(_handleAuthChange(user));
      },
      onError: (Object error, StackTrace stackTrace) {
        if (_disposed) return;

        ++_requestId;

        _profile = null;

        _setError('Unable to verify your session. Please try again.');
      },
    );
  }

  Future<void> _handleAuthChange(
    AuthUser? user, {
    bool forceRefresh = false,
    bool isInitialRestore = false,
  }) async {
    if (_disposed) return;

    if (user == null) {
      ++_requestId;

      _user = null;
      _profile = null;

      _setState(AuthSessionState.unauthenticated);
      return;
    }

    final isSameUser = _user?.id == user.id;

    if (!forceRefresh && isSameUser && _state != AuthSessionState.error) {
      _user = user;
      return;
    }

    final requestId = ++_requestId;

    if (!isSameUser) {
      _profile = null;
    }

    _user = user;

    _setState(
      isInitialRestore
          ? AuthSessionState.initializing
          : AuthSessionState.refreshing,
    );

    try {
      final profile = await profileRepository.getCurrentProfile();

      if (!_isCurrentRequest(requestId)) return;

      if (profile.id != user.id) {
        _setError('Unable to verify your profile. Please try again.');
        return;
      }

      _profile = profile;

      _resolveProfileState(profile);
    } catch (_) {
      if (!_isCurrentRequest(requestId)) return;

      _setError('Unable to load your profile. Please try again.');
    }
  }

  void _resolveProfileState(Profile profile) {
    if (!profile.hasUsername) {
      _setState(AuthSessionState.usernameRequired);
      return;
    }

    if (!profile.hasCurrency) {
      _setState(AuthSessionState.currencyRequired);
      return;
    }

    if (!profile.onboardingCompleted) {
      _setState(AuthSessionState.onboardingIncomplete);
      return;
    }

    _setState(AuthSessionState.authenticated);
  }

  Future<void> refreshProfile() async {
    final user = _user;

    if (_disposed || user == null) return;

    await _handleAuthChange(user, forceRefresh: true);
  }

  Future<void> retry() async {
    await initialize();
  }

  bool _isCurrentRequest(int requestId) {
    return !_disposed && requestId == _requestId;
  }

  void _setState(AuthSessionState state) {
    if (_disposed) return;

    _state = state;
    _errorMessage = null;

    notifyListeners();
  }

  void _setError(String message) {
    if (_disposed) return;

    _state = AuthSessionState.error;
    _errorMessage = message;

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    ++_requestId;

    unawaited(_authSubscription?.cancel());

    super.dispose();
  }
}
