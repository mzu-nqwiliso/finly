import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/router/route_paths.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/states/auth_session_state.dart';
import 'package:finly/features/authentication/presentation/screens/auth_screen.dart';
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
                extra: phoneNumber,
              );
            },
          ),
        ),
      ),

      GoRoute(
        name: RouteNames.otpVerificationScreen,
        path: RoutePaths.otpVerificationScreen,

        redirect: (context, state) {
          final phoneNumber = state.extra;

          if (phoneNumber is! String || phoneNumber.isEmpty) {
            return RoutePaths.phoneNumberScreen;
          }

          return null;
        },

        pageBuilder: (context, state) {
          final phoneNumber = state.extra as String;

          return _fadePage(
            state,
            OtpVerificationScreen(
              phoneNumber: phoneNumber,

              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.goNamed(RouteNames.phoneNumberScreen);
                }
              },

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
      RoutePaths.authScreen => currentPath,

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
