import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/command.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            action,
            style: TextStyle(color: ctx.queueLessColors.danger),
          ),
        ),
      ],
    ),
  );
  return ok == true;
}

void toastFailure(BuildContext context, Result<void>? r) {
  if (r is Failure<void> && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(r.error.toString())));
  }
}

Future<void> runCommand(BuildContext context, Command0<void> c) async {
  await c.execute();
  if (c.completed) HapticFeedback.mediumImpact();
  if (context.mounted) toastFailure(context, c.result);
}
