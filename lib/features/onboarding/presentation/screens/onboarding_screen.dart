import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/domain/results/auth_result.dart';
import 'package:finly/features/authentication/presentation/controllers/auth_screen_controller.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

  bool get _isBusy => _controller.isLoading;

  AuthScreenController _createController() {
    return AuthScreenController(repository: ref.read(authRepositoryProvider));
  }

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
        break;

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

  Widget _buildHeader() {
    return Align(
      alignment: Alignment.centerRight,
      child: AppButton(
        label: 'Sign in',
        size: AppButtonSize.sm,
        height: 44,
        fullWidth: false,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.info,
        borderRadius: AppDimensions.radiusFull,
        enabled: !_isBusy,
        onPressed: () => context.pushNamed(RouteNames.authScreen),
      ),
    );
  }

  Widget _buildIntroduction() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(
          AppAssets.onboardingImage1,
          width: 150,
          height: 120,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),

        const SizedBox(height: AppDimensions.spacing24),

        Text(
          'Take control of your money',
          style: AppTextStyles.displayMedium.copyWith(height: 1.25),
        ),

        const SizedBox(height: AppDimensions.spacing12),

        Text(
          'Understand your spending, build better money habits '
          'and manage your finances with confidence.',
          style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
        ),
      ],
    );
  }

  Widget _buildAuthenticationActions() {
    return Column(
      children: [
        AppButton(
          label: 'Continue with Google',
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.white,
          borderRadius: AppDimensions.radiusFull,
          leading: SvgPicture.asset(
            AppAssets.googleLogo,
            width: 22,
            height: 22,
            excludeFromSemantics: true,
          ),
          enabled: !_isBusy,
          isLoading: _controller.activeMethod == AuthMethod.google,
          onPressed: () => _controller.run(AuthMethod.google),
        ),

        const SizedBox(height: AppDimensions.spacing12),

        AppButton(
          label: 'Continue with Apple',
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.white,
          borderRadius: AppDimensions.radiusFull,
          leading: SvgPicture.asset(
            AppAssets.appleIcon,
            width: 22,
            height: 22,
            excludeFromSemantics: true,
            colorFilter: const ColorFilter.mode(
              AppColors.white,
              BlendMode.srcIn,
            ),
          ),
          enabled: false,
          onPressed: null,
        ),

        const SizedBox(height: AppDimensions.spacing16),

        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.border, height: 1)),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing12,
              ),
              child: Text('or', style: AppTextStyles.bodySmall),
            ),

            const Expanded(child: Divider(color: AppColors.border, height: 1)),
          ],
        ),

        const SizedBox(height: AppDimensions.spacing16),

        AppButton(
          label: 'Sign up with email',
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          borderRadius: AppDimensions.radiusFull,
          enabled: !_isBusy,
          onPressed: () => context.pushNamed(RouteNames.emailAddressScreen),
        ),
      ],
    );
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
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    return ScrollConfiguration(
                      behavior: ScrollConfiguration.of(
                        context,
                      ).copyWith(scrollbars: false),
                      child: SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppDimensions.screenPadding,
                                AppDimensions.spacing16,
                                AppDimensions.screenPadding,
                                AppDimensions.spacing32,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildHeader(),

                                  const SizedBox(
                                    height: AppDimensions.spacing24,
                                  ),

                                  const Spacer(),

                                  _buildIntroduction(),

                                  const SizedBox(
                                    height: AppDimensions.spacing32,
                                  ),

                                  _buildAuthenticationActions(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
