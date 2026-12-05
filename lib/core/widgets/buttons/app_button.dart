import 'package:flutter/material.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';

enum AppButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.md,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth = 1,
    this.height,
    this.width,
    this.fullWidth = true,
    this.borderRadius = AppDimensions.radius12,
    this.padding,
    this.textStyle,
    this.leading,
    this.trailing,
    this.iconSize,
    this.iconSpacing,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;

  final AppButtonSize size;

  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;

  final double? height;
  final double? width;
  final bool fullWidth;
  final EdgeInsetsGeometry? padding;

  final TextStyle? textStyle;
  final Widget? leading;
  final Widget? trailing;
  final double? iconSize;
  final double? iconSpacing;

  final bool isLoading;
  final bool enabled;

  double get _defaultHeight => switch (size) {
    AppButtonSize.sm => 40,
    AppButtonSize.md => AppDimensions.buttonHeight,
    AppButtonSize.lg => 60,
  };

  EdgeInsetsGeometry get _defaultPadding => switch (size) {
    AppButtonSize.sm => const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacing12,
    ),
    AppButtonSize.md => const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacing20,
    ),
    AppButtonSize.lg => const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacing24,
    ),
  };

  TextStyle get _defaultTextStyle => switch (size) {
    AppButtonSize.sm => AppTextStyles.labelLarge.copyWith(fontSize: 13),
    AppButtonSize.md => AppTextStyles.labelLarge,
    AppButtonSize.lg => AppTextStyles.labelLarge.copyWith(fontSize: 16),
  };

  double get _defaultIconSize => switch (size) {
    AppButtonSize.sm => 16,
    AppButtonSize.md => 20,
    AppButtonSize.lg => 24,
  };

  double get _defaultIconSpacing => switch (size) {
    AppButtonSize.sm => 6,
    AppButtonSize.md => AppDimensions.spacing8,
    AppButtonSize.lg => 10,
  };

  double get _loaderSize => switch (size) {
    AppButtonSize.sm => 16,
    AppButtonSize.md => 22,
    AppButtonSize.lg => 24,
  };

  @override
  Widget build(BuildContext context) {
    final buttonColor = backgroundColor ?? AppColors.primary;
    final textColor = foregroundColor ?? AppColors.white;
    final labelStyle = textStyle ?? _defaultTextStyle;
    final resolvedIconSize = iconSize ?? _defaultIconSize;
    final resolvedIconSpacing = iconSpacing ?? _defaultIconSpacing;

    return SizedBox(
      width: width ?? (fullWidth ? double.infinity : null),
      height: height ?? _defaultHeight,
      child: ElevatedButton(
        onPressed: enabled && !isLoading ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: textColor,
          disabledBackgroundColor: buttonColor,
          disabledForegroundColor: textColor.withValues(alpha: 0.7),
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          minimumSize: Size.zero,
          textStyle: labelStyle,
          padding: padding ?? _defaultPadding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          side: borderColor != null
              ? BorderSide(color: borderColor!, width: borderWidth)
              : BorderSide.none,
        ),
        child: isLoading
            ? SizedBox(
                width: _loaderSize,
                height: _loaderSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: textColor,
                ),
              )
            : IconTheme.merge(
                data: IconThemeData(size: resolvedIconSize),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      SizedBox(width: resolvedIconSpacing),
                    ],

                    Flexible(child: Text(label, textAlign: TextAlign.center)),

                    if (trailing != null) ...[
                      SizedBox(width: resolvedIconSpacing),
                      trailing!,
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
