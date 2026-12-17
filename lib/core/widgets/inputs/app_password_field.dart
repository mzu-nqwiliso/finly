import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.placeholder = 'Enter your password',
    this.focusNode,
    this.textInputAction = TextInputAction.done,
    this.autofillHints = const [AutofillHints.password],
    this.errorText,
    this.supportingText,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.borderRadius = AppDimensions.radius4,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;

  final String label;
  final String placeholder;

  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;

  final String? errorText;
  final String? supportingText;

  final bool enabled;
  final bool readOnly;
  final bool autofocus;

  final double borderRadius;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  late final FocusNode _internalFocusNode;

  bool _isPasswordVisible = false;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;

  bool get _hasError =>
      widget.errorText != null && widget.errorText!.isNotEmpty;

  String? get _message {
    if (_hasError) {
      return widget.errorText;
    }

    return widget.supportingText;
  }

  @override
  void initState() {
    super.initState();

    _internalFocusNode = FocusNode();
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant AppPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.focusNode != widget.focusNode) {
      final previousFocusNode = oldWidget.focusNode ?? _internalFocusNode;

      previousFocusNode.removeListener(_handleFocusChanged);
      _focusNode.addListener(_handleFocusChanged);
    }
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  Color get _borderColor {
    if (_hasError) {
      return AppColors.error;
    }

    if (_focusNode.hasFocus) {
      return AppColors.textSecondary;
    }

    return AppColors.border;
  }

  OutlineInputBorder _buildBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      borderSide: BorderSide(color: color, width: 1),
    );
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    _internalFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = _buildBorder(_borderColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: AppDimensions.spacing8),
        ],

        SizedBox(
          height: AppDimensions.inputHeight,
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            autofocus: widget.autofocus,
            obscureText: !_isPasswordVisible,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            autocorrect: false,
            enableSuggestions: false,
            maxLines: 1,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: widget.placeholder,
              suffixIcon: TextButton(
                onPressed: widget.enabled ? _togglePasswordVisibility : null,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  disabledForegroundColor: AppColors.textMuted,
                  minimumSize: const Size(64, AppDimensions.inputHeight),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing12,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  _isPasswordVisible ? 'Hide' : 'Show',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: widget.enabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 64,
                minHeight: AppDimensions.inputHeight,
              ),
              filled: true,
              fillColor: AppColors.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing16,
                vertical: AppDimensions.spacing12,
              ),
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              border: inputBorder,
              enabledBorder: inputBorder,
              focusedBorder: inputBorder,
              errorBorder: _buildBorder(AppColors.error),
              focusedErrorBorder: _buildBorder(AppColors.error),
              disabledBorder: _buildBorder(
                AppColors.border.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),

        if (_message != null && _message!.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spacing8),

          Text(
            _message!,
            style: AppTextStyles.bodySmall.copyWith(
              color: _hasError ? AppColors.error : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
