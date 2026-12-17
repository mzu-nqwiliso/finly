import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppVerificationCodeField extends StatefulWidget {
  const AppVerificationCodeField({
    super.key,
    required this.controller,
    this.focusNode,
    this.errorText,
    this.enabled = true,
    this.autofocus = true,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;

  final String? errorText;

  final bool enabled;
  final bool autofocus;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<AppVerificationCodeField> createState() =>
      _AppVerificationCodeFieldState();
}

class _AppVerificationCodeFieldState extends State<AppVerificationCodeField> {
  static const int _codeLength = 6;

  late final FocusNode _internalFocusNode;

  String? _lastCompletedCode;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;

  bool get _hasError =>
      widget.errorText != null && widget.errorText!.isNotEmpty;

  String get _code {
    final value = widget.controller.text;

    if (value.length <= _codeLength) {
      return value;
    }

    return value.substring(0, _codeLength);
  }

  int get _activeIndex {
    if (!_focusNode.hasFocus || !widget.enabled) {
      return -1;
    }

    if (_code.length >= _codeLength) {
      return _codeLength - 1;
    }

    return _code.length;
  }

  @override
  void initState() {
    super.initState();

    _internalFocusNode = FocusNode();

    _focusNode.addListener(_handleFocusChanged);
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppVerificationCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.focusNode != widget.focusNode) {
      final previousFocusNode = oldWidget.focusNode ?? _internalFocusNode;

      previousFocusNode.removeListener(_handleFocusChanged);
      _focusNode.addListener(_handleFocusChanged);
    }

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);

      widget.controller.addListener(_handleControllerChanged);

      _lastCompletedCode = null;
    }
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleCodeChanged(String value) {
    widget.onChanged?.call(value);

    if (value.length < _codeLength) {
      _lastCompletedCode = null;
      return;
    }

    if (value == _lastCompletedCode) {
      return;
    }

    _lastCompletedCode = value;
    widget.onCompleted?.call(value);
  }

  void _requestFocus() {
    if (!widget.enabled) return;

    _focusNode.requestFocus();

    widget.controller.selection = TextSelection.collapsed(
      offset: widget.controller.text.length,
    );
  }

  Color _borderColor(int index) {
    if (_hasError) {
      return AppColors.error;
    }

    if (!widget.enabled) {
      return AppColors.border.withValues(alpha: 0.6);
    }

    if (index == _activeIndex) {
      return AppColors.textSecondary;
    }

    return AppColors.border;
  }

  Widget _buildCodeCard(int index) {
    final hasDigit = index < _code.length;
    final digit = hasDigit ? _code[index] : '';

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: AppDimensions.inputHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.enabled
              ? AppColors.surface
              : AppColors.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppDimensions.radius4),
          border: Border.all(color: _borderColor(index), width: 1),
        ),
        child: Text(
          digit,
          style: AppTextStyles.titleLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildCodeCards() {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var index = 0; index < _codeLength; index++) ...[
            _buildCodeCard(index),

            if (index < _codeLength - 1)
              const SizedBox(width: AppDimensions.spacing8),
          ],
        ],
      ),
    );
  }

  Widget _buildHiddenInput() {
    return Positioned.fill(
      child: Opacity(
        opacity: 0.01,
        child: TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(_codeLength),
          ],
          maxLength: _codeLength,
          maxLines: 1,
          showCursor: false,
          enableInteractiveSelection: false,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: _handleCodeChanged,
          onTap: _requestFocus,
          style: const TextStyle(color: Colors.transparent),
          cursorColor: Colors.transparent,
          decoration: const InputDecoration(
            hintText: 'Verification code',
            counterText: '',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);

    widget.controller.removeListener(_handleControllerChanged);

    _internalFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _requestFocus,
          child: Stack(children: [_buildCodeCards(), _buildHiddenInput()]),
        ),

        if (_hasError) ...[
          const SizedBox(height: AppDimensions.spacing8),

          Text(
            widget.errorText!,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
