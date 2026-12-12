import 'dart:async';

import 'package:country_picker/country_picker.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/utils/phone_number_utils.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/core/widgets/inputs/app_phone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneNumberScreen extends StatefulWidget {
  const PhoneNumberScreen({
    super.key,
    required this.onContinue,
    required this.onBack,
  });

  final Future<void> Function(String phoneNumber) onContinue;
  final VoidCallback onBack;

  @override
  State<PhoneNumberScreen> createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends State<PhoneNumberScreen> {
  final TextEditingController _phoneController = TextEditingController();

  final FocusNode _phoneFocusNode = FocusNode();

  Country _selectedCountry = Country.parse('ZA');

  bool _isProcessing = false;
  bool _showError = false;

  Timer? _validationTimer;

  String _lastPhoneText = '';

  String? get _normalizedPhoneNumber => PhoneNumberUtils.toE164(
    _phoneController.text,
    countryCode: _selectedCountry.countryCode,
  );

  bool get _isValid => _normalizedPhoneNumber != null;

  bool get _canContinue => _isValid && !_isProcessing;

  String? get _errorMessage {
    if (_phoneController.text.trim().isEmpty || !_showError || _isValid) {
      return null;
    }

    return 'Please enter a valid phone number.';
  }

  String? get _successMessage {
    if (!_isValid) return null;

    return 'Phone number is valid';
  }

  @override
  void initState() {
    super.initState();

    _lastPhoneText = _phoneController.text;

    _phoneController.addListener(_onPhoneChanged);
  }

  void _onPhoneChanged() {
    final value = _phoneController.text;

    if (value == _lastPhoneText) return;

    _lastPhoneText = value;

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
        _showError =
            _phoneController.text.trim().isNotEmpty && !_isValid;
      });
    });
  }

  void _onCountryChanged(Country country) {
    if (_isProcessing) return;

    _validationTimer?.cancel();

    setState(() {
      _selectedCountry = country;

      _showError =
          _phoneController.text.trim().isNotEmpty && !_isValid;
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

    final phoneNumber = _normalizedPhoneNumber;

    if (phoneNumber == null) {
      setState(() {
        _showError = _phoneController.text.trim().isNotEmpty;
      });

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isProcessing = true;
      _showError = false;
    });

    try {
      await widget.onContinue(phoneNumber);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to send verification code. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _validationTimer?.cancel();

    _phoneController.removeListener(_onPhoneChanged);

    _phoneController.dispose();
    _phoneFocusNode.dispose();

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
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: AppDimensions.spacing32,
                          bottom: AppDimensions.spacing24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tell us your\nmobile number',
                              style: AppTextStyles.headlineMedium,
                            ),

                            const SizedBox(height: AppDimensions.spacing8),

                            Text(
                              "Enter your phone number and we'll "
                              'send you a verification code.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),

                            const SizedBox(height: AppDimensions.spacing24),

                            AppPhoneField(
                              controller: _phoneController,
                              focusNode: _phoneFocusNode,
                              country: _selectedCountry,
                              onCountryChanged: _onCountryChanged,
                              placeholder: 'Phone number',
                              errorText: _errorMessage,
                              successText: _successMessage,
                              enabled: !_isProcessing,
                              onSubmitted: (_) {
                                _onContinuePressed();
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                        children: const [
                          TextSpan(
                            text: 'By creating an account, you agree to our ',
                          ),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(
                            text: ' and acknowledge that you have read our ',
                          ),
                          TextSpan(
                            text: 'Privacy Policy.',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: AppDimensions.spacing16),
                    AppButton(
                      label: 'Continue',
                      enabled: _canContinue,
                      isLoading: _isProcessing,
                      backgroundColor: _isValid
                          ? AppColors.primary
                          : AppColors.surface,
                      borderRadius: AppDimensions.radiusFull,
                      onPressed: _onContinuePressed,
                    ),

                    const SizedBox(height: AppDimensions.spacing16),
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
