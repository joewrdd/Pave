import 'package:flutter/material.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The search input: dark field, neon search glyph, clear button.
class SearchInputField extends StatelessWidget {
  const SearchInputField({
    super.key,
    required this.controller,
    required this.hasText,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasText;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.md,
        vertical: context.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(context.radii.full),
        border: Border.all(
          color: hasText
              ? ConstantColors.neonVolt.withValues(alpha: 0.6)
              : context.appColors.borderDefault,
          width: context.borders.thin,
        ),
      ),
      child: Row(
        children: [
          PaveIcon(
            PaveIconShape.search,
            size: 20,
            active: hasText,
            color: hasText ? null : context.appColors.iconMuted,
          ),
          SizedBox(width: context.spacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              cursorColor: ConstantColors.neonVolt,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.appColors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(vertical: context.spacing.smd),
                hintText: 'Search books, authors, a vibe…',
                hintStyle: context.textStyles.bodyMedium?.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ),
          ),
          if (hasText)
            PavePressable(
              onTap: onClear,
              scale: 0.85,
              child: Padding(
                padding: EdgeInsets.all(context.spacing.xxs),
                child: PaveIcon(
                  PaveIconShape.close,
                  size: 18,
                  color: context.appColors.iconSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
