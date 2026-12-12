import 'dart:async';

import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/utils/email_utils.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/email_auth_controller.dart';

class EmailAddressScreen extends StatefulWidget {
  const EmailAddressScreen({
    super.key,
    required this.onContinue,
    required this.onBack,
  });

  final Future<void> Function(String email) onContinue;
  final VoidCallback onBack;

  @override
  State<EmailAddressScreen> createState() => _EmailAddressScreenState();
}

class _EmailAddressScreenState extends State<EmailAddressScreen> {
  final TextEditingController _emailController = TextEditingController();

  final FocusNode _emailFocusNode = FocusNode();

  Timer? _validationTimer;

  bool _isProcessing = false;
  bool _showError = false;

  String? get _normalizedEmail => EmailUtils.normalize(_emailController.text);

  bool get _isValid => _normalizedEmail != null;

  bool get _canContinue => _isValid && !_isProcessing;

  bool get _hasError =>
      _showError && _emailController.text.trim().isNotEmpty && !_isValid;

  String? get _validationMessage {
    if (_hasError) {
      return 'Please enter a valid email address.';
    }

    if (_isValid) {
      return 'Email address is valid';
    }

    return null;
  }

  Color get _validationColor =>
      _hasError ? AppColors.error : AppColors.textMuted;

  void _onEmailChanged(String value) {
    _validationTimer?.cancel();

    setState(() {
      _showError = false;
    });

    if (value.trim().isEmpty || _isValid) {
      return;
    }

    _validationTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;

      setState(() {
        _showError = _emailController.text.trim().isNotEmpty && !_isValid;
      });
    });
  }

  void _onBackPressed() {
    if (_isProcessing) return;

    FocusScope.of(context).unfocus();

    widget.onBack();
  }

  Future<void> _onContinuePressed() async {
    if (_isProcessing) return;

    _validationTimer?.cancel();

    final email = _normalizedEmail;

    if (email == null) {
      setState(() {
        _showError = _emailController.text.trim().isNotEmpty;
      });

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isProcessing = true;
      _showError = false;
    });

    try {
      await widget.onContinue(email);
    } catch (error) {
      if (!mounted) return;

      final message = error is EmailAuthActionException
          ? error.message
          : 'Unable to send the verification code. Please try again.';

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Widget _buildEmailInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeFocus(
          excluding: _isProcessing,
          child: IgnorePointer(
            ignoring: _isProcessing,
            child: AuthTextField(
              controller: _emailController,
              focusNode: _emailFocusNode,
              keyboardType: TextInputType.emailAddress,
              placeholder: 'Email address',
              borderColor: _hasError ? AppColors.error : null,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: _onEmailChanged,
            ),
          ),
        ),

        if (_validationMessage != null) ...[
          const SizedBox(height: AppDimensions.spacing8),

          Text(
            _validationMessage!,
            style: AppTextStyles.bodySmall.copyWith(color: _validationColor),
          ),
        ],
      ],
    );
  }

  Widget _buildLegalText() {
    return Text.rich(
      TextSpan(
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
          height: 1.6,
        ),
        children: const [
          TextSpan(text: 'By creating an account, you agree to our '),
          TextSpan(
            text: 'Terms of Service',
            style: TextStyle(color: AppColors.primary),
          ),
          TextSpan(text: ' and acknowledge that you have read our '),
          TextSpan(
            text: 'Privacy Policy.',
            style: TextStyle(color: AppColors.primary),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        _buildLegalText(),

        const SizedBox(height: AppDimensions.spacing16),

        AppButton(
          label: 'Continue',
          enabled: _canContinue,
          isLoading: _isProcessing,
          backgroundColor: _isValid ? AppColors.primary : AppColors.surface,
          borderRadius: AppDimensions.radiusFull,
          onPressed: _onContinuePressed,
        ),

        const SizedBox(height: AppDimensions.spacing16),
      ],
    );
  }

  @override
  void dispose() {
    _validationTimer?.cancel();

    _emailController.dispose();
    _emailFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_isProcessing) {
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
                      onPressed: _isProcessing ? null : _onBackPressed,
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
                                'Tell us your\nemail address',
                                style: AppTextStyles.headlineMedium,
                              ),

                              const SizedBox(height: AppDimensions.spacing8),

                              Text(
                                "Enter your email address and we'll "
                                'send you a verification code.',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  height: 1.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),

                              const SizedBox(height: AppDimensions.spacing24),

                              _buildEmailInput(),
                            ],
                          ),
                        ),
                      ),
                    ),

                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
