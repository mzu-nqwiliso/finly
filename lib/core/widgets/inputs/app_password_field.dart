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
  static const Duration _labelAnimationDuration = Duration(milliseconds: 160);

  late final FocusNode _internalFocusNode;

  bool _isPasswordVisible = false;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;

  bool get _hasLabel => widget.label.isNotEmpty;

  bool get _shouldFloatLabel =>
      _hasLabel && (_focusNode.hasFocus || widget.controller.text.isNotEmpty);

  bool get _hasError =>
      widget.errorText != null && widget.errorText!.isNotEmpty;

  String? get _message {
    if (_hasError) {
      return widget.errorText;
    }

    return widget.supportingText;
  }

  String? get _hintText {
    if (widget.placeholder.isEmpty) {
      return null;
    }

    if (!_hasLabel) {
      return widget.placeholder;
    }

    if (!_shouldFloatLabel || widget.placeholder == widget.label) {
      return null;
    }

    return widget.placeholder;
  }

  @override
  void initState() {
    super.initState();

    _internalFocusNode = FocusNode();
    _focusNode.addListener(_handleFocusChanged);
    widget.controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(covariant AppPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.focusNode != widget.focusNode) {
      final previousFocusNode = oldWidget.focusNode ?? _internalFocusNode;

      previousFocusNode.removeListener(_handleFocusChanged);
      _focusNode.addListener(_handleFocusChanged);
    }

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChanged);
      widget.controller.addListener(_handleTextChanged);
    }
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleTextChanged() {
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
    if (!widget.enabled) {
      return AppColors.border.withValues(alpha: 0.6);
    }

    if (_hasError) {
      return AppColors.error;
    }

    if (_focusNode.hasFocus) {
      return AppColors.textSecondary;
    }

    return AppColors.border;
  }

  Color get _labelColor {
    if (!widget.enabled) {
      return AppColors.textMuted;
    }

    if (_hasError) {
      return AppColors.error;
    }

    return _shouldFloatLabel ? AppColors.textSecondary : AppColors.textMuted;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    widget.controller.removeListener(_handleTextChanged);
    _internalFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: _labelAnimationDuration,
          curve: Curves.easeOut,
          height: AppDimensions.inputHeight,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                label: _hasLabel ? widget.label : null,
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
                    hintText: _hintText,
                    suffixIcon: TextButton(
                      onPressed: widget.enabled
                          ? _togglePasswordVisibility
                          : null,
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
                        style: AppTextStyles.labelSmall.copyWith(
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
                    isDense: true,
                    contentPadding: EdgeInsets.fromLTRB(
                      AppDimensions.spacing16,
                      _hasLabel ? AppDimensions.spacing20 : 0,
                      AppDimensions.spacing16,
                      _hasLabel ? AppDimensions.spacing4 : 0,
                    ),
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textMuted,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                ),
              ),

              if (_hasLabel)
                AnimatedPositioned(
                  duration: _labelAnimationDuration,
                  curve: Curves.easeOut,
                  top: _shouldFloatLabel ? 4 : 16,
                  left: AppDimensions.spacing16,
                  right: 72,
                  child: IgnorePointer(
                    child: AnimatedDefaultTextStyle(
                      duration: _labelAnimationDuration,
                      curve: Curves.easeOut,
                      style:
                          (_shouldFloatLabel
                                  ? AppTextStyles.bodySmall
                                  : AppTextStyles.bodyMedium)
                              .copyWith(color: _labelColor, height: 1.2),
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
            ],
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
