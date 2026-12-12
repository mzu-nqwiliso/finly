import 'dart:convert';

import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/router/route_paths.dart';
import 'package:finly/core/utils/email_utils.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/states/auth_session_state.dart';
import 'package:finly/features/authentication/presentation/screens/auth_screen.dart';
import 'package:finly/features/authentication/presentation/screens/email_address_screen.dart';
import 'package:finly/features/authentication/presentation/screens/phone_number_screen.dart';
import 'package:finly/features/authentication/presentation/screens/otp_verification_screen.dart';
import 'package:finly/features/error/presentation/screens/route_error_screen.dart';
import 'package:finly/features/home/presentation/screens/home_screen.dart';
import 'package:finly/features/onboarding/presentation/screens/notification_screen.dart';
import 'package:finly/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:finly/features/profile/domain/entities/profile.dart';
import 'package:finly/features/profile/presentation/screens/currency_screen.dart';
import 'package:finly/features/profile/presentation/screens/username_screen.dart';
import 'package:finly/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final sessionController = ref.watch(authSessionControllerProvider);

  final router = GoRouter(
    initialLocation: RoutePaths.splashScreen,
    extraCodec: const _OtpRouteArgumentsCodec(),
    refreshListenable: sessionController,

    redirect: (context, state) => resolveAuthRedirect(
      sessionState: sessionController.state,
      profile: sessionController.profile,
      uri: state.uri,
    ),

    errorBuilder: (context, state) => const RouteErrorScreen(),

    routes: [
      GoRoute(
        name: RouteNames.splashScreen,
        path: RoutePaths.splashScreen,
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: const SplashScreen()),
      ),

      GoRoute(
        name: RouteNames.onboardingScreen,
        path: RoutePaths.onboardingScreen,
        pageBuilder: (context, state) =>
            _fadePage(state, const OnboardingScreen()),
      ),

      GoRoute(
        name: RouteNames.usernameScreen,
        path: RoutePaths.usernameScreen,
        pageBuilder: (context, state) =>
            _fadePage(state, const UsernameScreen()),
      ),

      GoRoute(
        name: RouteNames.currencyScreen,
        path: RoutePaths.currencyScreen,
        pageBuilder: (context, state) =>
            _fadePage(state, const CurrencyScreen()),
      ),

      GoRoute(
        name: RouteNames.notificationScreen,
        path: RoutePaths.notificationScreen,
        pageBuilder: (context, state) =>
            _fadePage(state, const NotificationScreen()),
      ),

      GoRoute(
        name: RouteNames.homeScreen,
        path: RoutePaths.homeScreen,
        pageBuilder: (context, state) => _fadePage(state, const HomeScreen()),
      ),

      GoRoute(
        name: RouteNames.authScreen,
        path: RoutePaths.authScreen,
        pageBuilder: (context, state) => _fadePage(state, const AuthScreen()),
      ),

      // Phone number entry
      GoRoute(
        name: RouteNames.phoneNumberScreen,
        path: RoutePaths.phoneNumberScreen,
        pageBuilder: (context, state) => _fadePage(
          state,
          PhoneNumberScreen(
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed(RouteNames.onboardingScreen);
              }
            },

            onContinue: (phoneNumber) async {
              await context.pushNamed<void>(
                RouteNames.otpVerificationScreen,
                extra: _OtpRouteArguments.phone(phoneNumber),
              );
            },
          ),
        ),
      ),

      // Email address entry
      GoRoute(
        name: RouteNames.emailAddressScreen,
        path: RoutePaths.emailAddressScreen,
        pageBuilder: (context, state) => _fadePage(
          state,
          EmailAddressScreen(
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed(RouteNames.onboardingScreen);
              }
            },

            onContinue: (email) async {
              final controller = ref.read(emailAuthControllerProvider);

              await controller.requestCode(email);

              if (!context.mounted ||
                  sessionController.state != AuthSessionState.unauthenticated) {
                return;
              }

              await context.pushNamed<void>(
                RouteNames.otpVerificationScreen,
                extra: _OtpRouteArguments.email(email),
              );
            },
          ),
        ),
      ),

      // Shared phone and email verification
      GoRoute(
        name: RouteNames.otpVerificationScreen,
        path: RoutePaths.otpVerificationScreen,

        redirect: (context, state) {
          final arguments = state.extra;

          if (arguments is! _OtpRouteArguments) {
            return RoutePaths.onboardingScreen;
          }

          if (!arguments.isValid) {
            return arguments.isEmail
                ? RoutePaths.emailAddressScreen
                : RoutePaths.phoneNumberScreen;
          }

          return null;
        },

        pageBuilder: (context, state) {
          final arguments = state.extra;

          if (arguments is! _OtpRouteArguments || !arguments.isValid) {
            return _fadePage(state, const RouteErrorScreen());
          }

          void onBack() {
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(
                arguments.isEmail
                    ? RouteNames.emailAddressScreen
                    : RouteNames.phoneNumberScreen,
              );
            }
          }

          if (arguments.isEmail) {
            return _fadePage(
              state,
              OtpVerificationScreen.email(
                email: arguments.recipient,
                onBack: onBack,

                onConfirm: (code) async {
                  final controller = ref.read(emailAuthControllerProvider);

                  await controller.verifyCode(
                    email: arguments.recipient,
                    code: code,
                  );
                },

                onResend: () async {
                  final controller = ref.read(emailAuthControllerProvider);

                  await controller.resendCode(arguments.recipient);
                },
              ),
            );
          }

          return _fadePage(
            state,
            OtpVerificationScreen(
              phoneNumber: arguments.recipient,
              onBack: onBack,

              onConfirm: (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Phone verification is not enabled yet.'),
                  ),
                );
              },

              onResend: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('SMS delivery is not enabled yet.'),
                  ),
                );
              },
            ),
          );
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});

String? resolveAuthRedirect({
  required AuthSessionState sessionState,
  required Profile? profile,
  required Uri uri,
}) {
  final currentPath = uri.path;
  final isEditing = uri.queryParameters['edit'] == 'true';

  final destination = switch (sessionState) {
    AuthSessionState.initializing => RoutePaths.splashScreen,

    AuthSessionState.refreshing => switch (currentPath) {
      RoutePaths.splashScreen ||
      RoutePaths.onboardingScreen ||
      RoutePaths.authScreen ||
      RoutePaths.phoneNumberScreen ||
      RoutePaths.emailAddressScreen ||
      RoutePaths.otpVerificationScreen => currentPath,

      RoutePaths.usernameScreen when profile != null => currentPath,

      RoutePaths.currencyScreen when profile?.hasUsername == true =>
        currentPath,

      RoutePaths.notificationScreen
          when profile?.hasUsername == true && profile?.hasCurrency == true =>
        currentPath,

      RoutePaths.homeScreen
          when profile?.hasUsername == true &&
              profile?.hasCurrency == true &&
              profile?.onboardingCompleted == true =>
        currentPath,

      _ => RoutePaths.splashScreen,
    },

    AuthSessionState.unauthenticated => switch (currentPath) {
      RoutePaths.authScreen ||
      RoutePaths.phoneNumberScreen ||
      RoutePaths.emailAddressScreen ||
      RoutePaths.otpVerificationScreen => currentPath,

      _ => RoutePaths.onboardingScreen,
    },

    AuthSessionState.usernameRequired => RoutePaths.usernameScreen,

    AuthSessionState.currencyRequired =>
      currentPath == RoutePaths.usernameScreen && isEditing
          ? currentPath
          : RoutePaths.currencyScreen,

    AuthSessionState.onboardingIncomplete =>
      isEditing &&
              (currentPath == RoutePaths.usernameScreen ||
                  currentPath == RoutePaths.currencyScreen)
          ? currentPath
          : RoutePaths.notificationScreen,

    AuthSessionState.authenticated => RoutePaths.homeScreen,

    AuthSessionState.error => RoutePaths.splashScreen,
  };

  return currentPath == destination ? null : destination;
}

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 500),

    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}

final class _OtpRouteArguments {
  const _OtpRouteArguments.phone(this.recipient) : isEmail = false;

  const _OtpRouteArguments.email(this.recipient) : isEmail = true;

  final String recipient;
  final bool isEmail;

  bool get isValid {
    if (isEmail) {
      return EmailUtils.isValid(recipient);
    }

    return RegExp(r'^\+[1-9][0-9]{1,14}$').hasMatch(recipient);
  }
}

final class _OtpRouteArgumentsCodec extends Codec<Object?, Object?> {
  const _OtpRouteArgumentsCodec();

  @override
  Converter<Object?, Object?> get decoder => const _OtpRouteArgumentsDecoder();

  @override
  Converter<Object?, Object?> get encoder => const _OtpRouteArgumentsEncoder();
}

final class _OtpRouteArgumentsDecoder extends Converter<Object?, Object?> {
  const _OtpRouteArgumentsDecoder();

  @override
  Object? convert(Object? input) {
    if (input == null) return null;

    if (input case [String recipient, bool isEmail]) {
      return isEmail
          ? _OtpRouteArguments.email(recipient)
          : _OtpRouteArguments.phone(recipient);
    }

    throw FormatException('Unable to decode OTP route arguments: $input');
  }
}

final class _OtpRouteArgumentsEncoder extends Converter<Object?, Object?> {
  const _OtpRouteArgumentsEncoder();

  @override
  Object? convert(Object? input) {
    if (input == null) return null;

    if (input case _OtpRouteArguments(:final recipient, :final isEmail)) {
      return <Object?>[recipient, isEmail];
    }

    throw FormatException(
      'Unable to encode route arguments of type ${input.runtimeType}',
    );
  }
}
