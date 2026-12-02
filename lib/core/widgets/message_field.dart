import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MessageField extends StatelessWidget {
  const MessageField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;

  OutlineInputBorder _border(Color c, [double w = 1.5]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(color: context.queueLessColors.muted, fontSize: 14),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        minLines: 4,
        maxLines: 6,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: context.queueLessColors.surface,
          contentPadding: const EdgeInsets.all(16),
          enabledBorder: _border(context.queueLessColors.border),
          focusedBorder: _border(context.queueLessColors.primary, 2),
        ),
      ),
    ],
  );
}
