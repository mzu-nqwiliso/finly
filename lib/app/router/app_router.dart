import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/router/route_paths.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/states/auth_session_state.dart';
import 'package:finly/features/authentication/presentation/screens/auth_screen.dart';
import 'package:finly/features/error/presentation/screens/route_error_screen.dart';
import 'package:finly/features/onboarding/presentation/screens/onboarding_screen.dart';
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

    redirect: (context, state) {
      final currentPath = state.uri.path;
      final profile = sessionController.profile;

      final destination = switch (sessionController.state) {
        AuthSessionState.initializing => RoutePaths.splashScreen,

        AuthSessionState.refreshing => switch (currentPath) {
          RoutePaths.splashScreen ||
          RoutePaths.onboardingScreen ||
          RoutePaths.authScreen => currentPath,

          RoutePaths.usernameScreen when profile != null => currentPath,

          RoutePaths.currencyScreen when profile?.hasUsername == true =>
            currentPath,

          _ => RoutePaths.splashScreen,
        },

        AuthSessionState.unauthenticated =>
          currentPath == RoutePaths.authScreen
              ? RoutePaths.authScreen
              : RoutePaths.onboardingScreen,

        AuthSessionState.usernameRequired => RoutePaths.usernameScreen,

        AuthSessionState.currencyRequired =>
          currentPath == RoutePaths.usernameScreen &&
                  state.uri.queryParameters['edit'] == 'true'
              ? RoutePaths.usernameScreen
              : RoutePaths.currencyScreen,

        AuthSessionState.onboardingIncomplete ||
        AuthSessionState.authenticated ||
        AuthSessionState.error => RoutePaths.splashScreen,
      };

      return currentPath == destination ? null : destination;
    },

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
        name: RouteNames.authScreen,
        path: RoutePaths.authScreen,
        pageBuilder: (context, state) => _fadePage(state, const AuthScreen()),
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});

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
