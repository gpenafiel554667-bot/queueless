import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The one main action on a screen. Shows a spinner while it works.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.icon,
    this.danger = false,
  });

  final String label;
  final String? loadingLabel;
  final VoidCallback? onPressed;
  final bool loading, danger;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FilledButton(
        style: danger
            ? FilledButton.styleFrom(backgroundColor: AppColors.skippedFg)
            : null,
        // While loading, taps are ignored but the button keeps its color.
        onPressed: onPressed == null ? null : (loading ? () {} : onPressed),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: loading
              ? Row(
                  key: const ValueKey('loading'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Text(loadingLabel ?? label),
                  ],
                )
              : Row(
                  key: const ValueKey('label'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(label),
                  ],
                ),
        ),
      );
}

/// A second choice, with a clear border so people know it is a button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: 8),
          ],
          Text(label),
        ]),
      );
}

/// A text link. It is always underlined, so it is clear that it can be tapped.
class AppLink extends StatelessWidget {
  const AppLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.alignment = Alignment.center,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final Alignment alignment;
  final Color? color;

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignment,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: color ?? AppColors.blue,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(
            label,
            style: const TextStyle(
              decoration: TextDecoration.underline,
              decorationThickness: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}