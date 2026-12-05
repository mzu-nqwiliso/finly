import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/features/authentication/domain/results/auth_result.dart';
import 'package:finly/features/authentication/presentation/controllers/auth_screen_controller.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/widgets/auth_method_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:finly/app/router/route_names.dart';
import 'package:finly/features/profile/presentation/providers/profile_providers.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.controller});

  final AuthScreenController? controller;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late AuthScreenController _controller;
  late bool _ownsController;

  AuthScreenController _createController() {
    return AuthScreenController(repository: ref.read(authRepositoryProvider));
  }

  bool _isLoadingProfile = false;

  bool get _isBusy => _controller.isLoading || _isLoadingProfile;

  @override
  void initState() {
    super.initState();

    _ownsController = widget.controller == null;
    _controller = widget.controller ?? _createController();

    _controller.addListener(_handleAuthResult);
  }

  @override
  void didUpdateWidget(covariant OnboardingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleAuthResult);

      if (_ownsController) {
        _controller.dispose();
      }

      _ownsController = widget.controller == null;
      _controller = widget.controller ?? _createController();

      _controller.addListener(_handleAuthResult);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleAuthResult);

    if (_ownsController) {
      _controller.dispose();
    }

    super.dispose();
  }

  void _handleAuthResult() {
    if (!mounted) return;

    final result = _controller.consumeResult();

    switch (result) {
      case AuthSuccess():
        _navigateAfterAuthentication();

      case AuthFailure(:final type):
        final message = switch (type) {
          AuthFailureType.network =>
            'Check your internet connection and try again.',

          AuthFailureType.configuration =>
            'Google sign in is currently unavailable.',

          AuthFailureType.invalidCredentials =>
            'Unable to verify your Google account.',

          AuthFailureType.sessionUnavailable =>
            'Unable to establish a secure session.',

          AuthFailureType.providerUnavailable =>
            'Google sign in failed. Please try again.',

          AuthFailureType.unknown => 'Something went wrong. Please try again.',
        };

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));

      case AuthCancelled():
      case null:
        break;
    }
  }

  Future<void> _navigateAfterAuthentication() async {
    if (_isLoadingProfile) return;

    setState(() {
      _isLoadingProfile = true;
    });

    try {
      final repository = ref.read(profileRepositoryProvider);
      final profile = await repository.getCurrentProfile();

      if (!mounted) return;

      if (!profile.hasUsername) {
        context.goNamed(RouteNames.usernameScreen);
        return;
      }

      if (!profile.onboardingCompleted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username already configured.')),
        );

        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Welcome back!')));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to load your profile.'),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _navigateAfterAuthentication,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppAssets.onboardingBg),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.screenPadding,
                          vertical: AppDimensions.spacing16,
                        ),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Spacer(),

                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: SvgPicture.asset(
                                    AppAssets.onboardingImage1,
                                    width: 150,
                                    height: 120,
                                    fit: BoxFit.contain,
                                  ),
                                ),

                                const SizedBox(height: AppDimensions.spacing24),

                                RichText(
                                  text: TextSpan(
                                    style: AppTextStyles.displayMedium.copyWith(
                                      fontWeight: FontWeight.w400,
                                      height: 1.4,
                                    ),
                                    children: const [
                                      TextSpan(
                                        text: 'Take care ',
                                        style: AppTextStyles.displayMedium,
                                      ),
                                      TextSpan(
                                        text: 'of ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Your\nFinances Today!',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: AppDimensions.spacing8),

                                Text(
                                  'Understand your spending, build better money '
                                  'habits, and take control of your finances.',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    height: 1.5,
                                  ),
                                ),

                                const SizedBox(height: AppDimensions.spacing24),

                                AuthMethodButton(
                                  label: 'Continue with Google',
                                  leading: SvgPicture.asset(
                                    AppAssets.googleLogo,
                                    width: 20,
                                    height: 20,
                                  ),
                                  isLoading:
                                      _controller.activeMethod ==
                                          AuthMethod.google ||
                                      _isLoadingProfile,
                                  onPressed: _isBusy
                                      ? null
                                      : () =>
                                            _controller.run(AuthMethod.google),
                                ),

                                const SizedBox(height: AppDimensions.spacing12),

                                AuthMethodButton(
                                  label: 'Continue with Phone',
                                  leading: const Icon(Icons.phone, size: 20),
                                  isLoading:
                                      _controller.activeMethod ==
                                      AuthMethod.phone,
                                  onPressed: _isBusy
                                      ? null
                                      : () => _controller.run(AuthMethod.phone),
                                ),

                                const SizedBox(height: AppDimensions.spacing12),

                                AuthMethodButton(
                                  label: 'Continue with Email',
                                  leading: const Icon(Icons.email, size: 20),
                                  isLoading:
                                      _controller.activeMethod ==
                                      AuthMethod.email,
                                  onPressed: _isBusy
                                      ? null
                                      : () => _controller.run(AuthMethod.email),
                                ),

                                const SizedBox(height: AppDimensions.spacing12),

                                Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: AppDimensions.spacing4,
                                    children: [
                                      Text(
                                        'Already have an account?',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                      TextButton(
                                        onPressed: _isBusy
                                            ? null
                                            : () => _controller.run(
                                                AuthMethod.signIn,
                                              ),
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppColors.primary,
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(0, 44),
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child:
                                            _controller.activeMethod ==
                                                AuthMethod.signIn
                                            ? const SizedBox.square(
                                                dimension: 14,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: AppColors.primary,
                                                    ),
                                              )
                                            : Text(
                                                'Sign in',
                                                style: AppTextStyles.bodySmall
                                                    .copyWith(
                                                      color: AppColors.primary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: AppDimensions.spacing32),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
