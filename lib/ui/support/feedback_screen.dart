import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/message_field.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/report_repository.dart';
import '../auth/auth_view_model.dart';
import 'feedback_view_model.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => FeedbackViewModel(
      c.read<ReportRepository>(),
      c.read<AuthViewModel>().user?.role ?? UserRole.user,
    ),
    child: const _View(),
  );
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final _message = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<FeedbackViewModel>();
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await vm.send.execute((_rating, _message.text));
    if (!mounted) return;
    if (vm.send.completed) {
      messenger.showSnackBar(
        SnackBar(content: Text(strings.text('Thank you for your feedback!'))),
      );
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<FeedbackViewModel>();
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.queueLessColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(strings.text('Send feedback')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: ListenableBuilder(
            listenable: vm.send,
            builder: (context, _) {
              final r = vm.send.result;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.text('How is QueueLess working for you?'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var i = 1; i <= 5; i++)
                        IconButton(
                          tooltip:
                              '$i ${strings.text(i == 1 ? 'star' : 'stars')}',
                          iconSize: 36,
                          onPressed: () => setState(() => _rating = i),
                          icon: Icon(
                            i <= _rating ? Icons.star : Icons.star_border,
                            color: i <= _rating
                                ? context.queueLessColors.waitingForeground
                                : context.queueLessColors.muted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  MessageField(
                    label: strings.text('Your message (optional)'),
                    controller: _message,
                    hint: strings.text(
                      'What do you like? What should we improve?',
                    ),
                  ),
                  if (r is Failure<void>) ...[
                    const SizedBox(height: 16),
                    Text(
                      r.error.toString(),
                      style: TextStyle(
                        color: context.queueLessColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: vm.send.running ? null : _submit,
                    child: Text(
                      vm.send.running
                          ? strings.text('Sending...')
                          : strings.text('Send feedback'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
