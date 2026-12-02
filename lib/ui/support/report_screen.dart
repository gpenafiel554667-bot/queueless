import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/message_field.dart';
import '../../data/models/app_user.dart';
import '../../data/models/report.dart';
import '../../data/repositories/report_repository.dart';
import '../auth/auth_view_model.dart';
import 'my_reports_screen.dart';
import 'report_view_model.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => ReportViewModel(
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
  ReportCategory _category = ReportCategory.wrongNumber;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<ReportViewModel>();
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await vm.send.execute((_category, _message.text));
    if (!mounted) return;
    if (vm.send.completed) {
      messenger.showSnackBar(
        SnackBar(content: Text(strings.text('Report sent. Thank you!'))),
      );
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ReportViewModel>();
    final strings = AppStrings.of(context);
    final email = context.read<AuthViewModel>().user?.email ?? '';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.queueLessColors.background,
        surfaceTintColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const MyReportsScreen())),
            child: Text(strings.text('My reports')),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: ListenableBuilder(
            listenable: vm.send,
            builder: (context, _) {
              final r = vm.send.result;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.queueLessColors.dangerSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.report_problem_outlined,
                          color: context.queueLessColors.danger,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            strings.text('Something wrong? Tell us.'),
                            style: TextStyle(
                              color: context.queueLessColors.danger,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    strings.text('What kind of problem?'),
                    style: TextStyle(color: context.queueLessColors.muted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in ReportCategory.values)
                        ChoiceChip(
                          label: Text(strings.text(c.label)),
                          selected: _category == c,
                          showCheckmark: false,
                          selectedColor: context.queueLessColors.danger,
                          backgroundColor:
                              context.queueLessColors.doneBackground,
                          labelStyle: TextStyle(
                            color: _category == c
                                ? context.queueLessColors.onPrimary
                                : context.queueLessColors.doneForeground,
                            fontWeight: FontWeight.w700,
                          ),
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          onSelected: (_) => setState(() => _category = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  MessageField(
                    label: strings.text('What happened?'),
                    controller: _message,
                    hint: strings.text(
                      'For example: my number did not move for 30 minutes.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  HintLine(
                    strings
                        .text('We may email you at {email} about this report.')
                        .replaceAll('{email}', email),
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
                    style: FilledButton.styleFrom(
                      backgroundColor: context.queueLessColors.danger,
                    ),
                    onPressed: vm.send.running ? null : _submit,
                    child: Text(
                      vm.send.running
                          ? strings.text('Sending...')
                          : strings.text('Send report'),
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
