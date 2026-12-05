import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    this.label = '',
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.placeholder = '',
    this.prefixText,
    this.focusNode,
    this.borderColor,
    this.onChanged,
    this.autocorrect = true,
    this.enableSuggestions = true,
  });

  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final String placeholder;
  final String? prefixText;
  final FocusNode? focusNode;
  final Color? borderColor;
  final ValueChanged<String>? onChanged;
  final bool autocorrect;
  final bool enableSuggestions;

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radius4),
      borderSide: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacing8),
        ],
        TextField(
          controller: controller,
          focusNode: focusNode,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.white,
          ),
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacing4,
              vertical: AppDimensions.spacing12,
            ),
            filled: true,
            fillColor: AppColors.surface,
            border: inputBorder,
            enabledBorder: inputBorder,
            focusedBorder: inputBorder,
            hintText: placeholder,
            prefixText: prefixText,
            prefixStyle: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
