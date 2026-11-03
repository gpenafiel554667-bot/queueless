import 'package:flutter/material.dart';

class _TicketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final card = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & s, const Radius.circular(20)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, s.height / 2), radius: 10))
      ..addOval(
          Rect.fromCircle(center: Offset(s.width, s.height / 2), radius: 10));
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  bool shouldReclip(_) => false;
}

class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipPath(
        clipper: _TicketClipper(),
        child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(24),
            child: child),
      );
}

class QueueNumber extends StatelessWidget {
  const QueueNumber(this.number, {super.key});
  final String number;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Queue number $number',
        child: ExcludeSemantics(
          child: Text(number,
              style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -3,
                  height: 1)),
        ),
      );
}

class StatusTag extends StatelessWidget {
  const StatusTag(this.label, this.bg, this.fg, {super.key});
  final String label;
  final Color bg, fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(label,
            style: TextStyle(
                color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
      );
}