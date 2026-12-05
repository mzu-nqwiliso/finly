import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/results/auth_result.dart';
import '../services/google_auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.supabase,
    required this.googleAuthService,
  });

  final SupabaseClient supabase;
  final GoogleAuthService googleAuthService;

  Future<AuthResult>? _googleSignInRequest;

  @override
  Future<AuthResult> signInWithGoogle() {
    return _googleSignInRequest ??=
        _authenticateWithGoogle().whenComplete(() {
          _googleSignInRequest = null;
        });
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

        return const AuthFailure(
          type: AuthFailureType.sessionUnavailable,
        );
      }

      _log('Google authentication successful');

      return AuthSuccess(
        AuthUser(
          id: user.id,
          email: user.email,
        ),
      );
    } on GoogleSignInException catch (error) {
      _log('Google Sign In error: ${error.code}');

      return _mapGoogleFailure(error);
    } on GoogleCredentialsException {
      _log('Google credentials are missing or invalid');

      return const AuthFailure(
        type: AuthFailureType.invalidCredentials,
      );
    } on AuthRetryableFetchException {
      _log('Supabase network request failed');

      return const AuthFailure(
        type: AuthFailureType.network,
      );
    } on SocketException {
      _log('Network connection failed');

      return const AuthFailure(
        type: AuthFailureType.network,
      );
    } on TimeoutException {
      _log('Authentication request timed out');

      return const AuthFailure(
        type: AuthFailureType.network,
      );
    } on AuthException catch (error) {
      _log('Supabase Auth error code: ${error.code}');
      _log('Supabase Auth status: ${error.statusCode}');

      return const AuthFailure(
        type: AuthFailureType.providerUnavailable,
      );
    } catch (error) {
      _log('Unexpected error: ${error.runtimeType}');

      return const AuthFailure(
        type: AuthFailureType.unknown,
      );
    }
  }

  AuthResult _mapGoogleFailure(GoogleSignInException error) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled =>
      const AuthCancelled(),

      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
      const AuthFailure(
        type: AuthFailureType.configuration,
      ),

      _ => const AuthFailure(
        type: AuthFailureType.providerUnavailable,
      ),
    };
  }

  void _log(String message) {
    if (kDebugMode) {
      debugPrint('[Finly Auth] $message');
    }
  }
}