import 'package:flutter/material.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';

class AppConfirmationDialog extends StatelessWidget {
  const AppConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.confirmColor = AppColors.primary,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final Color confirmColor;

  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
    Color confirmColor = AppColors.primary,
    bool barrierDismissible = true,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AppConfirmationDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        confirmColor: confirmColor,
      ),
    );

    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radius8),
      ),
      titlePadding: const EdgeInsets.fromLTRB(
        AppDimensions.spacing24,
        AppDimensions.spacing24,
        AppDimensions.spacing24,
        AppDimensions.spacing12,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing24,
      ),
      actionsPadding: const EdgeInsets.all(AppDimensions.spacing16),
      title: Text(title, style: AppTextStyles.titleLarge),
      content: Text(
        message,
        style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
      ),
      actions: [
        AppButton(
          label: cancelLabel,
          size: AppButtonSize.sm,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.textSecondary,
          fullWidth: false,
          borderRadius: AppDimensions.radius4,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: confirmLabel,
          size: AppButtonSize.sm,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.primary,
          fullWidth: false,
          borderRadius: AppDimensions.radius4,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
