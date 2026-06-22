import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Themed `TextFormField` — single source of truth for the app's input look.
class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    required this.title,
    required this.example,
    this.isDescription = false,
    this.controller,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.onFieldSubmitted,
    this.onTap,
    this.initialValue,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autovalidateMode,
    this.suffixIcon,
    this.forceErrorBorder = false,
    this.scrollPadding,
    this.inputFormatters,
  });

  final String title;
  final String example;
  final bool isDescription;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onFieldSubmitted;
  final GestureTapCallback? onTap;
  final String? initialValue;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final AutovalidateMode? autovalidateMode;
  final Widget? suffixIcon;
  final bool forceErrorBorder;
  final EdgeInsets? scrollPadding;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final isMultiLine = (maxLines ?? 1) > 1;

    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      onSaved: onSaved,
      onFieldSubmitted: onFieldSubmitted,
      onTap: onTap,
      initialValue: initialValue,
      focusNode: focusNode,
      keyboardType:
          keyboardType ?? (isMultiLine ? TextInputType.multiline : null),
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      textAlignVertical:
          isMultiLine ? TextAlignVertical.top : TextAlignVertical.center,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      enabled: enabled,
      readOnly: readOnly,
      obscureText: obscureText,
      autovalidateMode: autovalidateMode,
      scrollPadding: scrollPadding ?? EdgeInsets.all(context.spacing.md),
      cursorColor: context.appColors.slate500,
      style: context.textStyles.bodySmall?.copyWith(
        color: context.appColors.textPrimary,
      ),
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.spacing.mds,
          vertical: context.spacing.textField,
        ),
        fillColor: context.appColors.slate100,
        filled: true,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        alignLabelWithHint: isMultiLine,
        suffixIcon: suffixIcon,
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        label: Text(
          title,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.appColors.slate500.withValues(
              alpha: context.opacity.disabled,
            ),
          ),
        ),
        hintText: example,
        enabledBorder: OutlineInputBorder(
          borderRadius: context.radii.mdBorder,
          borderSide: BorderSide(
            color: forceErrorBorder
                ? context.colors.error
                : context.appColors.slate200,
            width: context.borders.thin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: context.radii.mdBorder,
          borderSide: BorderSide(
            color: forceErrorBorder
                ? context.colors.error
                : context.appColors.textPrimary,
            width: context.borders.thin,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: context.radii.mdBorder,
          borderSide: BorderSide(
            color: context.appColors.slate200,
            width: context.borders.thin,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: context.radii.mdBorder,
          borderSide: BorderSide(
            color: context.colors.error,
            width: context.borders.thin,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: context.radii.mdBorder,
          borderSide: BorderSide(
            color: context.colors.error,
            width: context.borders.thin,
          ),
        ),
        errorStyle: context.textStyles.bodySmall?.copyWith(
          color: context.colors.error,
        ),
      ),
    );
  }
}
