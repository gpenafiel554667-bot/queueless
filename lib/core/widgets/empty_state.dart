import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_buttons.dart';
import 'motion.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: FadeSlideIn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutBack,
                  builder: (context, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: const Icon(Icons.confirmation_number_outlined,
                      size: 64, color: AppColors.blue),
                ),
                const SizedBox(height: 16),
                Text(title,
                    textAlign: TextAlign.center, style: AppText.heading),
                const SizedBox(height: 8),
                Text(message,
                    textAlign: TextAlign.center, style: AppText.subtitle),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: PrimaryButton(
                        label: actionLabel!, onPressed: onAction),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}