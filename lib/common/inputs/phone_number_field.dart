import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Country-code + phone number input.
///
/// Default country prefix is configurable; the field accepts digits only
/// and exposes the raw national number. For full international handling,
/// pair with the `phonecodes` package's country picker.
class PhoneNumberField extends StatelessWidget {
  const PhoneNumberField({
    super.key,
    required this.controller,
    this.countryCode = '+1',
    this.onCountryTap,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.hintText = 'Phone number',
    this.maxLength = 15,
  });

  final TextEditingController controller;
  final String countryCode;
  final VoidCallback? onCountryTap;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final String hintText;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.componentSizes.inputHeight,
      decoration: BoxDecoration(
        color: context.appColors.surfaceSubtle,
        borderRadius: context.radii.mdBorder,
        border: Border.all(
          color: context.appColors.borderDefault,
          width: context.borders.thin,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onCountryTap,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(context.radii.md),
              bottomLeft: Radius.circular(context.radii.md),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.spacing.mds),
              child: Text(
                countryCode,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: context.appColors.neutralWhite,
                ),
              ),
            ),
          ),
          Container(
            width: context.borders.thin,
            color: context.appColors.borderDefault,
          ),
          Expanded(
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              cursorColor: ConstantColors.neonVolt,
              onChanged: onChanged,
              onFieldSubmitted: onSubmitted,
              validator: validator,
              maxLength: maxLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.appColors.neutralWhite,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: context.textStyles.bodyMedium?.copyWith(
                  color: context.appColors.textMuted,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: context.spacing.mds,
                ),
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
