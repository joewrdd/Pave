import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Configurable search input with optional backdrop blur + focused border.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hintText,
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.autofocus = false,
    this.textInputAction,
    this.height,
    this.borderRadius,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.borderWidth,
    this.boxShadow,
    this.horizontalInset,
    this.iconSpacing,
    this.contentRightPadding,
    this.leadingIconColor,
    this.leadingIconSize,
    this.leadingIconAlpha,
    this.showClear = false,
    this.clearIconSize,
    this.clearIconColor,
    this.clearButtonPadding,
    this.textStyle,
    this.hintStyle,
    this.useBackdropBlur = false,
    this.backdropBlurSigma = 10,
    this.semanticLabel,
  });

  final String hintText;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double? borderWidth;
  final List<BoxShadow>? boxShadow;
  final double? horizontalInset;
  final double? iconSpacing;
  final double? contentRightPadding;
  final Color? leadingIconColor;
  final double? leadingIconSize;
  final double? leadingIconAlpha;
  final bool showClear;
  final double? clearIconSize;
  final Color? clearIconColor;
  final EdgeInsets? clearButtonPadding;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final bool useBackdropBlur;
  final double backdropBlurSigma;
  final String? semanticLabel;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  @override
  void initState() {
    super.initState();
    if (widget.focusNode != null && widget.focusedBorderColor != null) {
      widget.focusNode!.addListener(_onFocusChange);
    }
  }

  @override
  void didUpdateWidget(covariant SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      if (widget.focusNode != null && widget.focusedBorderColor != null) {
        widget.focusNode!.addListener(_onFocusChange);
      }
    }
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.height ?? context.componentSizes.iconButtonSize;
    final radius = widget.borderRadius ?? BorderRadius.circular(context.radii.full);
    final fill = widget.fillColor ?? context.colors.surface;
    final isFocused = widget.focusNode?.hasFocus ?? false;
    final borderColor = (isFocused && widget.focusedBorderColor != null)
        ? widget.focusedBorderColor!
        : (widget.borderColor ?? Colors.transparent);
    final borderWidth = widget.borderWidth ?? context.borders.thin;
    final leadingInset = widget.horizontalInset ?? context.spacing.md;
    final iconSpacing = widget.iconSpacing ?? context.spacing.sm;
    final contentRight = widget.contentRightPadding ?? 0;

    final leadingBase = widget.leadingIconColor ?? context.appColors.slate500;
    final leadingIcon = Icon(
      LucideIcons.search,
      size: widget.leadingIconSize ?? context.iconSizes.md,
      color: widget.leadingIconAlpha != null
          ? leadingBase.withValues(alpha: widget.leadingIconAlpha!)
          : leadingBase,
    );

    final field = TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: widget.textStyle ?? context.textStyles.bodySmall,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: widget.hintStyle,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        isDense: true,
        isCollapsed: true,
      ),
    );

    final trailing = widget.showClear
        ? GestureDetector(
            onTap: widget.onClear,
            child: Padding(
              padding: widget.clearButtonPadding ??
                  EdgeInsets.only(right: context.spacing.md),
              child: Icon(
                LucideIcons.x,
                size: widget.clearIconSize ?? context.iconSizes.sm,
                color: widget.clearIconColor ?? context.appColors.slate400,
              ),
            ),
          )
        : SizedBox(width: leadingInset);

    final container = Container(
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: widget.boxShadow,
      ),
      child: Row(
        children: [
          SizedBox(width: leadingInset),
          leadingIcon,
          SizedBox(width: iconSpacing),
          Expanded(child: field),
          if (contentRight > 0) SizedBox(width: contentRight),
          trailing,
        ],
      ),
    );

    final wrapped = widget.useBackdropBlur
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: widget.backdropBlurSigma,
                sigmaY: widget.backdropBlurSigma,
              ),
              child: container,
            ),
          )
        : container;

    if (widget.semanticLabel != null) {
      return Semantics(
        label: widget.semanticLabel,
        textField: true,
        child: wrapped,
      );
    }
    return wrapped;
  }
}
