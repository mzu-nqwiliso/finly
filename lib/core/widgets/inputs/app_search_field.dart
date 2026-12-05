import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    this.placeholder = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.backgroundColor = AppColors.surface,
    this.borderColor,
    this.borderRadius = AppDimensions.radius8,
    this.height = AppDimensions.inputHeight,
    this.showSearchIcon = true,
    this.showClearButton = true,
    this.enabled = true,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String placeholder;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  final Color backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final double height;

  final bool showSearchIcon;
  final bool showClearButton;
  final bool enabled;
  final bool autofocus;

  void _clearSearch() {
    controller.clear();
    onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      borderSide: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!),
    );

    return SizedBox(
      height: height,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, child) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            autofocus: autofocus,
            autocorrect: false,
            enableSuggestions: false,
            maxLines: 1,
            textInputAction: TextInputAction.search,
            textAlignVertical: TextAlignVertical.center,
            cursorColor: AppColors.primary,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              filled: true,
              fillColor: backgroundColor,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing16,
                vertical: AppDimensions.spacing12,
              ),
              border: inputBorder,
              enabledBorder: inputBorder,
              focusedBorder: inputBorder,
              disabledBorder: inputBorder,
              prefixIcon: showSearchIcon
                  ? const Icon(
                      Icons.search,
                      color: AppColors.textMuted,
                      size: 20,
                    )
                  : null,
              suffixIcon: showClearButton && value.text.isNotEmpty
                  ? IconButton(
                      onPressed: enabled ? _clearSearch : null,
                      tooltip: 'Clear search',
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
