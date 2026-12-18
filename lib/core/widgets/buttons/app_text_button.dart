import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.fullWidth = false,
    this.height = 40,
    this.foregroundColor = AppColors.primary,
    this.disabledForegroundColor = AppColors.textMuted,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacing8,
    ),
  });

  final String label;
  final VoidCallback? onPressed;

  final bool enabled;
  final bool fullWidth;
  final double height;

  final Color foregroundColor;
  final Color disabledForegroundColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && onPressed != null;
    final resolvedColor = isEnabled ? foregroundColor : disabledForegroundColor;

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height,
      child: TextButton(
        onPressed: isEnabled ? onPressed : null,
        style: TextButton.styleFrom(
          foregroundColor: foregroundColor,
          disabledForegroundColor: disabledForegroundColor,
          minimumSize: Size.zero,
          padding: padding,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius4),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: resolvedColor,
            decoration: TextDecoration.underline,
            decorationColor: resolvedColor,
            decorationThickness: 1,
          ),
        ),
      ),
    );
  }
}
