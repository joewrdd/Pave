import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// 6-digit OTP / verification-code input.
///
/// Auto-advances focus on digit entry and auto-submits when [length] digits
/// are entered. Backspace on an empty cell moves focus back.
class VerificationCodeField extends StatefulWidget {
  const VerificationCodeField({
    super.key,
    required this.onChanged,
    this.onCompleted,
    this.length = 6,
    this.autofocus = true,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final int length;
  final bool autofocus;

  @override
  State<VerificationCodeField> createState() => _VerificationCodeFieldState();
}

class _VerificationCodeFieldState extends State<VerificationCodeField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _emit() {
    final code = _controllers.map((c) => c.text).join();
    widget.onChanged(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call(code);
    }
  }

  void _onChanged(String value, int index) {
    if (value.length > 1) {
      _controllers[index].text = value.characters.last;
    }
    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (i) {
        return SizedBox(
          width: context.componentSizes.iconButtonSizeLg,
          height: context.componentSizes.iconButtonSizeLg,
          child: TextField(
            controller: _controllers[i],
            focusNode: _focusNodes[i],
            autofocus: widget.autofocus && i == 0,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            cursorColor: ConstantColors.neonVolt,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: context.textStyles.titleLarge?.copyWith(
              color: context.appColors.neutralWhite,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: context.appColors.surfaceSubtle,
              border: OutlineInputBorder(
                borderRadius: context.radii.mdBorder,
                borderSide: BorderSide(
                  color: context.appColors.borderDefault,
                  width: context.borders.thin,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: context.radii.mdBorder,
                borderSide: BorderSide(
                  color: context.appColors.borderDefault,
                  width: context.borders.thin,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: context.radii.mdBorder,
                borderSide: const BorderSide(
                  color: ConstantColors.neonVolt,
                  width: 1.5,
                ),
              ),
            ),
            onChanged: (v) => _onChanged(v, i),
          ),
        );
      }),
    );
  }
}
