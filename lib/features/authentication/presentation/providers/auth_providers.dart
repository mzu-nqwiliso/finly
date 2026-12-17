import 'package:finly/app/config/app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../data/services/google_auth_service.dart';
import '../../domain/repositories/auth_repository.dart';

import '../../../profile/presentation/providers/profile_providers.dart';
import '../controllers/auth_session_controller.dart';
import '../controllers/email_auth_controller.dart';
import '../controllers/password_sign_in_controller.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final googleSignInProvider = Provider<GoogleSignIn>(
  (ref) => GoogleSignIn.instance,
);

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthServiceImpl(
    googleSignIn: ref.watch(googleSignInProvider),
    webClientId: AppConfig.googleWebClientId,
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    supabase: ref.watch(supabaseClientProvider),
    googleAuthService: ref.watch(googleAuthServiceProvider),
  );
});

final authSessionControllerProvider = Provider<AuthSessionController>((ref) {
  final controller = AuthSessionController(
    authRepository: ref.watch(authRepositoryProvider),
    profileRepository: ref.watch(profileRepositoryProvider),
  );

  ref.onDispose(controller.dispose);

  return controller;
});

final emailAuthControllerProvider = Provider<EmailAuthController>((ref) {
  return EmailAuthController(repository: ref.watch(authRepositoryProvider));
});

final passwordSignInControllerProvider =
    Provider.autoDispose<PasswordSignInController>((ref) {
      final controller = PasswordSignInController(
        repository: ref.watch(authRepositoryProvider),
      );

      ref.onDispose(controller.dispose);
      return controller;
    });
