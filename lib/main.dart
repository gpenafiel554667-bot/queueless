import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/ticket_card.dart';

void main() => runApp(const QueueLessApp());

class QueueLessApp extends StatelessWidget {
  const QueueLessApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'QueueLess',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const PreviewScreen(),
      );
}

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('My Queue',
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                TicketCard(
                  child: Column(children: const [
                    Text('Your number',
                        style: TextStyle(color: AppColors.muted)),
                    SizedBox(height: 8),
                    QueueNumber('A-026'),
                    SizedBox(height: 12),
                    StatusTag('Waiting', AppColors.waitingBg,
                        AppColors.waitingFg),
                  ]),
                ),
                const Spacer(),
                FilledButton(
                    onPressed: () {}, child: const Text('Join Queue')),
              ],
            ),
          ),
        ),
      );
}