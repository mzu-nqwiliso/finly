import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.onBack,
    this.onConfirm,
    this.onResend,
  });

  final String phoneNumber;
  final VoidCallback onBack;
  final ValueChanged<String>? onConfirm;
  final VoidCallback? onResend;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _codeController = TextEditingController();

  bool get _isValid => _codeController.text.length == 6;

  void _onCodeChanged(String value) {
    setState(() {});
  }

  void _onBackPressed() {
    FocusScope.of(context).unfocus();

    widget.onBack();
  }

  void _onConfirmPressed() {
    if (!_isValid || widget.onConfirm == null) return;

    FocusScope.of(context).unfocus();

    widget.onConfirm?.call(_codeController.text);
  }

  Widget _buildHeading() {
    return Text.rich(
      TextSpan(
        style: AppTextStyles.headlineMedium,
        children: [
          const TextSpan(text: 'Please enter the code\nsent to '),
          TextSpan(
            text: widget.phoneNumber,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeInput() {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radius4),
      borderSide: BorderSide.none,
    );

    return SizedBox(
      height: AppDimensions.inputHeight,
      child: TextField(
        controller: _codeController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        autocorrect: false,
        enableSuggestions: false,
        cursorColor: AppColors.primary,
        style: AppTextStyles.bodyLarge.copyWith(
          color: AppColors.textPrimary,
          // letterSpacing: 3,
        ),
        onChanged: _onCodeChanged,
        onSubmitted: (_) => _onConfirmPressed(),
        decoration: InputDecoration(
          hintText: 'Confirmation code',
          hintStyle: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textMuted,
          ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacing12,
            vertical: AppDimensions.spacing12,
          ),
          border: inputBorder,
          enabledBorder: inputBorder,
          focusedBorder: inputBorder,
        ),
      ),
    );
  }

  Widget _buildResendCode() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Didn't receive the code?", style: AppTextStyles.bodySmall),
        TextButton(
          onPressed: widget.onResend,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacing4,
            ),
            minimumSize: Size.zero,
          ),
          child: Text(
            'Resend code',
            style: AppTextStyles.bodySmall.copyWith(
              color: widget.onResend != null
                  ? AppColors.primary
                  : AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        AppButton(
          label: 'Confirm code',
          enabled: _isValid && widget.onConfirm != null,
          backgroundColor: _isValid ? AppColors.primary : AppColors.surface,
          foregroundColor: _isValid ? AppColors.white : AppColors.textMuted,
          borderRadius: AppDimensions.radiusFull,
          onPressed: _onConfirmPressed,
        ),
        const SizedBox(height: AppDimensions.spacing16),
      ],
    );
  }

  @override
  void dispose() {
    _codeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                      onPressed: _onBackPressed,
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.white,
                      ),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: AppDimensions.spacing32,
                          bottom: AppDimensions.spacing24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeading(),

                            const SizedBox(height: AppDimensions.spacing24),

                            _buildCodeInput(),

                            const SizedBox(height: AppDimensions.spacing8),

                            _buildResendCode(),
                          ],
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
