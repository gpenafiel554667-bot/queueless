import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StatBox extends StatelessWidget {
  const StatBox(this.label, this.value, {super.key});
  final String label, value;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.queueLessColors.surfaceRaised,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.queueLessColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.queueLessColors.muted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
