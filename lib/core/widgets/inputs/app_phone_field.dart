import 'package:country_picker/country_picker.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/screens/country_selection_screen.dart';
import 'package:flutter/material.dart';

class AppPhoneField extends StatefulWidget {
  const AppPhoneField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountryChanged,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.placeholder = 'Phone number',
    this.errorText,
    this.successText,
    this.enabled = true,
    this.autofocus = false,
  });
  final TextEditingController controller;
  final Country country;

  final ValueChanged<Country> onCountryChanged;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  final FocusNode? focusNode;

  final String placeholder;
  final String? errorText;
  final String? successText;

  final bool enabled;
  final bool autofocus;

  @override
  State<AppPhoneField> createState() => _AppPhoneFieldState();
}

class _AppPhoneFieldState extends State<AppPhoneField> {
  bool _isSelectingCountry = false;

  bool get _hasError =>
      widget.errorText != null && widget.errorText!.isNotEmpty;

  String? get _validationMessage =>
      _hasError ? widget.errorText : widget.successText;

  Color get _validationColor =>
      _hasError ? AppColors.error : AppColors.textMuted;

  Future<void> _openCountrySelection() async {
    if (!widget.enabled || _isSelectingCountry) return;

    _isSelectingCountry = true;

    FocusScope.of(context).unfocus();

    try {
      final selectedCountry = await Navigator.of(context).push<Country>(
        MaterialPageRoute<Country>(
          builder: (context) =>
              CountrySelectionScreen(selectedCountry: widget.country),
        ),
      );

      if (!mounted || !widget.enabled || selectedCountry == null) {
        return;
      }

      widget.onCountryChanged(selectedCountry);
    } finally {
      _isSelectingCountry = false;
    }
  }

  Widget _buildCountrySelector() {
    return Semantics(
      button: true,
      label: 'Select country. ${widget.country.name}',
      child: InkWell(
        onTap: widget.enabled ? _openCountrySelection : null,
        borderRadius: BorderRadius.circular(AppDimensions.radius4),
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppDimensions.spacing12,
            right: AppDimensions.spacing4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.country.flagEmoji,
                style: const TextStyle(fontSize: 18),
              ),

              const SizedBox(width: AppDimensions.spacing8),

              Text(
                '+${widget.country.phoneCode}',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(width: AppDimensions.spacing4),

              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radius4),
      borderSide: _hasError
          ? const BorderSide(color: AppColors.error)
          : BorderSide.none,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: AppDimensions.inputHeight,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            textAlignVertical: TextAlignVertical.center,
            autofillHints: const [AutofillHints.telephoneNumber],
            autocorrect: false,
            enableSuggestions: false,
            maxLines: 1,
            cursorColor: AppColors.primary,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            decoration: InputDecoration(
              hintText: widget.placeholder,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              filled: true,
              fillColor: AppColors.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing4,
                vertical: AppDimensions.spacing12,
              ),
              prefixIcon: _buildCountrySelector(),
              prefixIconConstraints: const BoxConstraints(
                minHeight: AppDimensions.inputHeight,
              ),
              border: inputBorder,
              enabledBorder: inputBorder,
              focusedBorder: inputBorder,
              disabledBorder: inputBorder,
            ),
          ),
        ),

        if (_validationMessage != null && _validationMessage!.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spacing8),

          Text(
            _validationMessage!,
            style: AppTextStyles.bodySmall.copyWith(color: _validationColor),
          ),
        ],
      ],
    );
  }
}
