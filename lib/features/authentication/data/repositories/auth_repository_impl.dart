import 'dart:async';
import 'dart:io';

import 'package:finly/core/utils/email_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/results/auth_result.dart';
import '../services/google_auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.supabase, required this.googleAuthService});

  final SupabaseClient supabase;
  final GoogleAuthService googleAuthService;

  Future<AuthResult>? _googleSignInRequest;

  @override
  Future<AuthResult> signInWithGoogle() {
    return _googleSignInRequest ??= _authenticateWithGoogle().whenComplete(() {
      _googleSignInRequest = null;
    });
  }

  @override
  Future<AuthUser> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = EmailUtils.normalize(email);

    if (normalizedEmail == null) {
      throw const PasswordSignInException(
        type: PasswordSignInFailureType.invalidEmail,
      );
    }

    // Do not enforce new password creation rules on existing credentials.
    if (password.isEmpty) {
      throw const PasswordSignInException(
        type: PasswordSignInFailureType.invalidCredentials,
      );
    }

    try {
      final response = await supabase.auth.signInWithPassword(
        email: normalizedEmail,
        password: password,
      );

      final user = response.user;
      if (user == null || response.session == null) {
        throw const PasswordSignInException(
          type: PasswordSignInFailureType.sessionUnavailable,
        );
      }

      return AuthUser(id: user.id, email: user.email);
    } on PasswordSignInException {
      rethrow;
    } on AuthRetryableFetchException {
      throw const PasswordSignInException(
        type: PasswordSignInFailureType.network,
      );
    } on SocketException {
      throw const PasswordSignInException(
        type: PasswordSignInFailureType.network,
      );
    } on TimeoutException {
      throw const PasswordSignInException(
        type: PasswordSignInFailureType.network,
      );
    } on AuthException catch (error) {
      final type = error.statusCode == '429'
          ? PasswordSignInFailureType.rateLimited
          : switch (error.code) {
              'invalid_credentials' ||
              'email_not_confirmed' ||
              'user_not_found' => PasswordSignInFailureType.invalidCredentials,
              'over_request_rate_limit' =>
                PasswordSignInFailureType.rateLimited,
              'email_provider_disabled' || 'provider_disabled' =>
                PasswordSignInFailureType.providerUnavailable,
              _ => PasswordSignInFailureType.unknown,
            };

      throw PasswordSignInException(type: type);
    } catch (_) {
      throw const PasswordSignInException(
        type: PasswordSignInFailureType.unknown,
      );
    }
  }

  @override
  Future<void> requestEmailOtp(String email) async {
    final normalizedEmail = _normalizeEmail(email);

    await _executeEmailOtp<void>(() async {
      _log('Requesting email verification code');

      await supabase.auth.signInWithOtp(
        email: normalizedEmail,
        shouldCreateUser: true,
      );

      _log('Email verification request accepted');
    }, fallback: EmailOtpFailureType.deliveryFailed);
  }

  @override
  Future<void> resendEmailOtp(String email) {
    return requestEmailOtp(email);
  }

  @override
  Future<AuthUser> verifyEmailOtp({
    required String email,
    required String code,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final normalizedCode = code.replaceAll('-', '').trim();

    if (!RegExp(r'^[0-9]{6}$').hasMatch(normalizedCode)) {
      throw const EmailOtpException(type: EmailOtpFailureType.invalidCode);
    }

    return _executeEmailOtp<AuthUser>(() async {
      _log('Verifying email code');

      final response = await supabase.auth.verifyOTP(
        email: normalizedEmail,
        token: normalizedCode,
        type: OtpType.email,
      );

      final user = response.user;

      if (user == null || response.session == null) {
        throw const EmailOtpException(
          type: EmailOtpFailureType.sessionUnavailable,
        );
      }

      _log('Email authentication successful');
      return AuthUser(id: user.id, email: user.email);
    }, fallback: EmailOtpFailureType.unknown);
  }

  String _normalizeEmail(String email) {
    final normalizedEmail = EmailUtils.normalize(email);

    if (normalizedEmail == null) {
      throw const EmailOtpException(type: EmailOtpFailureType.invalidEmail);
    }

    return normalizedEmail;
  }

  Future<T> _executeEmailOtp<T>(
    Future<T> Function() action, {
    required EmailOtpFailureType fallback,
  }) async {
    try {
      return await action();
    } on EmailOtpException {
      rethrow;
    } on AuthRetryableFetchException {
      _log('Email authentication request failed');
      throw const EmailOtpException(type: EmailOtpFailureType.network);
    } on SocketException {
      _log('Network connection failed');
      throw const EmailOtpException(type: EmailOtpFailureType.network);
    } on TimeoutException {
      _log('Email authentication request timed out');
      throw const EmailOtpException(type: EmailOtpFailureType.network);
    } on AuthException catch (error) {
      _log('Supabase Auth error code: ${error.code}');
      _log('Supabase Auth status: ${error.statusCode}');
      throw EmailOtpException(
        type: _mapEmailOtpFailure(error, fallback: fallback),
      );
    } catch (error) {
      _log('Unexpected error: ${error.runtimeType}');
      throw EmailOtpException(type: fallback);
    }
  }

  EmailOtpFailureType _mapEmailOtpFailure(
    AuthException error, {
    required EmailOtpFailureType fallback,
  }) {
    if (error.statusCode == '429') {
      return EmailOtpFailureType.rateLimited;
    }

    return switch (error.code) {
      'otp_expired' || 'invalid_credentials' => EmailOtpFailureType.invalidCode,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => EmailOtpFailureType.rateLimited,
      'email_address_invalid' => EmailOtpFailureType.invalidEmail,
      'email_provider_disabled' ||
      'otp_disabled' ||
      'provider_disabled' => EmailOtpFailureType.providerUnavailable,
      'email_address_not_authorized' => EmailOtpFailureType.deliveryFailed,
      _ => fallback,
    };
  }

  @override
  Future<AuthUser?> restoreSession() async {
    var session = supabase.auth.currentSession;

    if (session == null) {
      return null;
    }

    if (session.isExpired) {
      _log('Refreshing expired session');

      final response = await supabase.auth.refreshSession();

      session = response.session;
    }

    return _mapSessionUser(session);
  }

  @override
  Stream<AuthUser?> get authStateChanges {
    return supabase.auth.onAuthStateChange.map(
      (state) => _mapSessionUser(state.session),
    );
  }

  AuthUser? _mapSessionUser(Session? session) {
    final user = session?.user;

    if (user == null) {
      return null;
    }

    return AuthUser(id: user.id, email: user.email);
  }

  Future<AuthResult> _authenticateWithGoogle() async {
    try {
      _log('Requesting Google credentials');

      final credentials = await googleAuthService.authenticate();

      _log('Google credentials received');
      _log('Authenticating with Supabase');

      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: credentials.idToken,
        accessToken: credentials.accessToken,
      );

      _log('Supabase response received');
      _log('User exists: ${response.user != null}');
      _log('Session exists: ${response.session != null}');

      final user = response.user;

      if (user == null || response.session == null) {
        _log('Failed to establish an authenticated session');

        return const AuthFailure(type: AuthFailureType.sessionUnavailable);
      }

      _log('Google authentication successful');

      return AuthSuccess(AuthUser(id: user.id, email: user.email));
    } on GoogleSignInException catch (error) {
      _log('Google Sign In error: ${error.code}');

      return _mapGoogleFailure(error);
    } on GoogleCredentialsException {
      _log('Google credentials are missing or invalid');

      return const AuthFailure(type: AuthFailureType.invalidCredentials);
    } on AuthRetryableFetchException {
      _log('Supabase network request failed');

      return const AuthFailure(type: AuthFailureType.network);
    } on SocketException {
      _log('Network connection failed');

      return const AuthFailure(type: AuthFailureType.network);
    } on TimeoutException {
      _log('Authentication request timed out');

      return const AuthFailure(type: AuthFailureType.network);
    } on AuthException catch (error) {
      _log('Supabase Auth error code: ${error.code}');
      _log('Supabase Auth status: ${error.statusCode}');

      return const AuthFailure(type: AuthFailureType.providerUnavailable);
    } catch (error) {
      _log('Unexpected error: ${error.runtimeType}');

      return const AuthFailure(type: AuthFailureType.unknown);
    }
  }

  @override
  Future<void> signOut() async {
    _log('Signing out');

    final user = supabase.auth.currentUser;
    final hasGoogleIdentity =
        user?.appMetadata['provider'] == 'google' ||
        (user?.identities?.any((identity) => identity.provider == 'google') ??
            false);

    if (hasGoogleIdentity) {
      try {
        await googleAuthService.signOut();
      } catch (error) {
        _log('Google sign out failed: ${error.runtimeType}');
      }
    }

    await supabase.auth.signOut(scope: SignOutScope.local);

    _log('Sign out successful');
  }

  AuthResult _mapGoogleFailure(GoogleSignInException error) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled => const AuthCancelled(),

      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError => const AuthFailure(
        type: AuthFailureType.configuration,
      ),

      _ => const AuthFailure(type: AuthFailureType.providerUnavailable),
    };
  }

  void _log(String message) {
    if (kDebugMode) {
      debugPrint('[Finly Auth] $message');
    }
  }
}
