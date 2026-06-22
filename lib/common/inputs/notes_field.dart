import 'package:flutter/material.dart';

import 'custom_textform.dart';

/// Multi-line notes / description input — convenience wrapper around
/// [CustomTextFormField].
class NotesField extends StatelessWidget {
  const NotesField({
    super.key,
    required this.title,
    required this.example,
    this.controller,
    this.maxLines = 4,
    this.minLines = 3,
    this.maxLength,
    this.onChanged,
  });

  final String title;
  final String example;
  final TextEditingController? controller;
  final int maxLines;
  final int minLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: CustomTextFormField(
        title: title,
        example: example,
        isDescription: true,
        controller: controller,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        onChanged: onChanged,
        textCapitalization: TextCapitalization.sentences,
      ),
    );
  }
}
