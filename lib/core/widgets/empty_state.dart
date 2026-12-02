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
              duration: motionDuration(
                context,
                const Duration(milliseconds: 500),
              ),
              curve: Curves.easeOutBack,
              builder: (context, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: ExcludeSemantics(
                child: CustomPaint(
                  size: Size(168, 128),
                  painter: _QueueEmptyPainter(colors: context.queueLessColors),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: AppText.heading),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: AppText.subtitle),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: PrimaryButton(label: actionLabel!, onPressed: onAction),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _QueueEmptyPainter extends CustomPainter {
  const _QueueEmptyPainter({required this.colors});

  final QueueLessColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 4);
    canvas.drawCircle(center, 54, Paint()..color = colors.primarySoft);

    final ticketRect = Rect.fromCenter(center: center, width: 112, height: 62);
    final ticket = Path()
      ..addRRect(
        RRect.fromRectAndRadius(ticketRect, const Radius.circular(14)),
      );
    final notches = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(ticketRect.left, center.dy), radius: 7),
      )
      ..addOval(
        Rect.fromCircle(center: Offset(ticketRect.right, center.dy), radius: 7),
      );
    final ticketWithNotches = Path.combine(
      PathOperation.difference,
      ticket,
      notches,
    );

    canvas.drawShadow(
      ticketWithNotches,
      colors.ink.withValues(alpha: 0.18),
      5,
      true,
    );
    canvas.drawPath(ticketWithNotches, Paint()..color = colors.primary);

    final detailPaint = Paint()
      ..color = colors.onPrimary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - 24, center.dy - 10),
      Offset(center.dx + 24, center.dy - 10),
      detailPaint,
    );
    canvas.drawLine(
      Offset(center.dx - 24, center.dy + 5),
      Offset(center.dx + 12, center.dy + 5),
      detailPaint..color = colors.onPrimary.withValues(alpha: 0.7),
    );

    final queuePaint = Paint()..color = colors.primaryDark;
    for (var i = 0; i < 3; i++) {
      final x = center.dx - 24 + i * 24;
      canvas.drawCircle(Offset(x, size.height - 10), 5, queuePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _QueueEmptyPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
