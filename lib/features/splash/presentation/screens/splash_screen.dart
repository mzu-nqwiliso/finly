import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/states/auth_session_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) return;

    setState(() {
      _isSigningOut = true;
    });

    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to sign out. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionController = ref.watch(authSessionControllerProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF111313),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppAssets.appBackground),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPadding,
              ),
              child: AnimatedBuilder(
                animation: sessionController,
                builder: (context, _) {
                  final state = sessionController.state;

                  final destinationPending =
                      state == AuthSessionState.currencyRequired ||
                      state == AuthSessionState.onboardingIncomplete ||
                      state == AuthSessionState.authenticated;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        AppAssets.finlyLogo,
                        width: 124,
                        height: 54,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),

                      const SizedBox(height: AppDimensions.spacing24),

                      if (state == AuthSessionState.error) ...[
                        Text(
                          sessionController.errorMessage ??
                              'Something went wrong. Please try again.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium,
                        ),

                        const SizedBox(height: AppDimensions.spacing16),

                        AppButton(
                          label: 'Try again',
                          fullWidth: false,
                          size: AppButtonSize.sm,
                          onPressed: sessionController.retry,
                        ),
                      ] else if (destinationPending) ...[
                        const Text(
                          'Your session has been restored.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium,
                        ),

                        const SizedBox(height: AppDimensions.spacing16),

                        AppButton(
                          label: 'Sign out',
                          size: AppButtonSize.sm,
                          fullWidth: false,
                          backgroundColor: Colors.transparent,
                          foregroundColor: AppColors.textSecondary,
                          enabled: !_isSigningOut,
                          isLoading: _isSigningOut,
                          onPressed: _signOut,
                        ),
                      ] else ...[
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            strokeCap: StrokeCap.round,
                            color: AppColors.primary,
                            backgroundColor: AppColors.background,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
