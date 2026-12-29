import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

class TeduhTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String? helperText;
  final bool isPassword;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final bool? autocorrect;
  final bool? enableSuggestions;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? prefixIcon;
  final String? prefixText;
  final TextStyle? prefixStyle;
  final Widget? suffixIcon;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final int errorMaxLines;
  final Color? fillColor;
  final double? borderRadius;

  const TeduhTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.helperText,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.focusNode,
    this.autofillHints,
    this.autocorrect,
    this.enableSuggestions,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.prefixIcon,
    this.prefixText,
    this.prefixStyle,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.errorMaxLines = 3,
    this.fillColor,
    this.borderRadius,
  });

  @override
  State<TeduhTextField> createState() => _TeduhTextFieldState();
}

class _TeduhTextFieldState extends State<TeduhTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  OutlineInputBorder? _buildCustomBorder(Color color, double width) {
    if (widget.borderRadius == null) return null;
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius!),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final effectiveFormatters = <TextInputFormatter>[
      ...?widget.inputFormatters,
      if (widget.maxLength != null)
        LengthLimitingTextInputFormatter(widget.maxLength!),
    ];

    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      textCapitalization: widget.textCapitalization,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      autocorrect: widget.autocorrect ?? !widget.isPassword,
      enableSuggestions: widget.enableSuggestions ?? !widget.isPassword,
      inputFormatters: effectiveFormatters.isEmpty ? null : effectiveFormatters,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      minLines: widget.isPassword ? null : widget.minLines,
      maxLength: widget.maxLength,
      buildCounter: widget.maxLength != null
          ? (_, {required currentLength, required isFocused, maxLength}) =>
                const SizedBox.shrink()
          : null,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: widget.hintText,
        helperText: widget.helperText,
        helperStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.mutedText,
          fontSize: 11.5,
        ),
        errorMaxLines: widget.errorMaxLines,
        filled: widget.fillColor != null ? true : null,
        fillColor: widget.fillColor,
        prefixIcon: widget.prefixIcon,
        prefixText: widget.prefixText,
        prefixStyle: widget.prefixStyle,
        enabledBorder: _buildCustomBorder(
          AppColors.forestGreen.withValues(alpha: 0.35),
          1.2,
        ),
        focusedBorder: _buildCustomBorder(AppColors.forestGreen, 1.5),
        errorBorder: _buildCustomBorder(AppColors.errorRed, 1.2),
        focusedErrorBorder: _buildCustomBorder(AppColors.errorRed, 1.6),
        suffixIcon: widget.isPassword
            ? Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: IconButton(
                  icon: Icon(
                    _obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.forestGreen.withValues(alpha: 0.6),
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                ),
              )
            : widget.suffixIcon,
      ),
    );
  }
}
