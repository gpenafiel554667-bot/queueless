import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/repositories/report_repository.dart';
import 'my_reports_view_model.dart';
import 'report_status_tag.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => MyReportsViewModel(c.read<ReportRepository>()),
    child: const _View(),
  );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyReportsViewModel>();
    final strings = AppStrings.of(context);
    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (vm.reports.isEmpty) {
      body = EmptyState(
        title: strings.text('No reports yet'),
        message: strings.text(
          'Problems you report will show here with their status.',
        ),
      );
    } else {
      body = ListView.separated(
        itemCount: vm.reports.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final r = vm.reports[i];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.queueLessColors.surfaceRaised,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.queueLessColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.text(r.category.label),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    reportStatusTag(context, r.status, strings: strings),
                  ],
                ),
                const SizedBox(height: 6),
                Text(r.message, maxLines: 3, overflow: TextOverflow.ellipsis),
                if (r.createdAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('MMM d, h:mm a').format(r.createdAt!),
                    style: TextStyle(
                      color: context.queueLessColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.queueLessColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(strings.text('My reports')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: body,
        ),
      ),
    );
  }
}
