import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/utils/email_utils.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/core/widgets/inputs/app_password_field.dart';
import 'package:finly/core/widgets/inputs/app_text_field.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.onForgotPassword});

  final VoidCallback? onForgotPassword;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  String? _emailError;
  String? _passwordError;

  void _onBackPressed() {
    final controller = ref.read(passwordSignInControllerProvider);

    if (controller.isLoading) return;

    FocusScope.of(context).unfocus();

    if (context.canPop()) {
      context.pop();
      return;
    }

    context.goNamed(RouteNames.onboardingScreen);
  }

  void _onEmailChanged(String value) {
    final controller = ref.read(passwordSignInControllerProvider);

    if (_emailError != null) {
      setState(() {
        _emailError = null;
      });
    } else {
      setState(() {});
    }

    controller.clearError();
  }

  void _onPasswordChanged(String value) {
    final controller = ref.read(passwordSignInControllerProvider);

    if (_passwordError != null) {
      setState(() {
        _passwordError = null;
      });
    } else {
      setState(() {});
    }

    controller.clearError();
  }

  bool _validateForm() {
    final emailValue = _emailController.text.trim();
    final passwordValue = _passwordController.text;

    String? emailError;
    String? passwordError;

    if (emailValue.isEmpty) {
      emailError = 'Enter your email address.';
    } else if (!EmailUtils.isValid(emailValue)) {
      emailError = 'Enter a valid email address.';
    }

    if (passwordValue.isEmpty) {
      passwordError = 'Enter your password.';
    }

    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });

    if (emailError != null) {
      _emailFocusNode.requestFocus();
      return false;
    }

    if (passwordError != null) {
      _passwordFocusNode.requestFocus();
      return false;
    }

    return true;
  }

  Future<void> _onSignInPressed() async {
    final controller = ref.read(passwordSignInControllerProvider);

    if (controller.isLoading || !_validateForm()) {
      return;
    }

    final email = EmailUtils.normalize(_emailController.text);

    if (email == null) {
      setState(() {
        _emailError = 'Enter a valid email address.';
      });

      _emailFocusNode.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();

    final signedIn = await controller.signIn(
      email: email,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (signedIn) {
      TextInput.finishAutofillContext();
    }
  }

  void _onForgotPasswordPressed() {
    final controller = ref.read(passwordSignInControllerProvider);

    if (controller.isLoading) return;

    FocusScope.of(context).unfocus();

    final action = widget.onForgotPassword;

    if (action != null) {
      action();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password recovery will be added next.')),
    );
  }

  Widget _buildForm() {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            label: 'Email address',
            placeholder: 'Enter your email address',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            errorText: _emailError,
            showClearButton: true,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: _onEmailChanged,
            onSubmitted: (_) {
              _passwordFocusNode.requestFocus();
            },
          ),

          const SizedBox(height: AppDimensions.spacing12),

          AppPasswordField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            label: 'Password',
            placeholder: 'Enter your password',
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            errorText: _passwordError,
            onChanged: _onPasswordChanged,
            onSubmitted: (_) {
              _onSignInPressed();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAuthenticationError(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.spacing12),
      child: Text(
        message,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.error,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildFooter({required bool isLoading}) {
    return Column(
      children: [
        AppButton(
          label: 'Sign in',
          enabled: !isLoading,
          isLoading: isLoading,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          borderRadius: AppDimensions.radius4,
          onPressed: _onSignInPressed,
        ),

        const SizedBox(height: AppDimensions.spacing8),

        TextButton(
          onPressed: isLoading ? null : _onForgotPasswordPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            disabledForegroundColor: AppColors.textMuted,
            minimumSize: const Size(double.infinity, AppDimensions.spacing48),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacing16,
            ),
          ),
          child: Text(
            'Forgot password?',
            style: AppTextStyles.labelLarge.copyWith(
              color: isLoading ? AppColors.textMuted : AppColors.primary,
            ),
          ),
        ),

        const SizedBox(height: AppDimensions.spacing8),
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
      ],
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(passwordSignInControllerProvider);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final authenticationError = controller.errorMessage;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _onBackPressed();
            }
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              systemNavigationBarColor: AppColors.background,
              systemNavigationBarIconBrightness: Brightness.light,
            ),
            child: Scaffold(
              backgroundColor: AppColors.background,
              resizeToAvoidBottomInset: true,
              body: DecoratedBox(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppAssets.appBackground),
                    fit: BoxFit.cover,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: controller.isLoading
                              ? null
                              : _onBackPressed,
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.white,
                          ),
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                        ),

                        Expanded(
                          child: ScrollConfiguration(
                            behavior: ScrollConfiguration.of(
                              context,
                            ).copyWith(scrollbars: false),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.only(
                                top: AppDimensions.spacing32,
                                bottom: AppDimensions.spacing24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Welcome back',
                                    style: AppTextStyles.headlineMedium,
                                  ),

                                  const SizedBox(
                                    height: AppDimensions.spacing8,
                                  ),

                                  Text(
                                    'Sign in to your FINLYY '
                                    'account.',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      height: 1.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: AppDimensions.spacing32,
                                  ),

                                  IgnorePointer(
                                    ignoring: controller.isLoading,
                                    child: _buildForm(),
                                  ),

                                  if (authenticationError != null)
                                    _buildAuthenticationError(
                                      authenticationError,
                                    ),

                                  const SizedBox(
                                    height: AppDimensions.spacing24,
                                  ),

                                  _buildFooter(isLoading: controller.isLoading),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
