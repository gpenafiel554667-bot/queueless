import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/report.dart';
import '../admin/admin_helpers.dart';
import '../support/report_status_tag.dart';
import 'reports_admin_view_model.dart';

class ReportsAdminScreen extends StatefulWidget {
  const ReportsAdminScreen({super.key});

  @override
  State<ReportsAdminScreen> createState() => _ReportsAdminScreenState();
}

class _ReportsAdminScreenState extends State<ReportsAdminScreen> {
  int _tab = 0;

  String _when(DateTime? d) =>
      d == null ? '' : DateFormat('MMM d, h:mm a').format(d);

  BoxDecoration get _card => BoxDecoration(
    color: context.queueLessColors.surfaceRaised,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: context.queueLessColors.border),
  );

  Widget _report(BuildContext context, ReportsAdminViewModel vm, Report r) {
    final strings = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.text(r.category.label),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              reportStatusTag(context, r.status, strings: strings),
            ],
          ),
          const SizedBox(height: 6),
          Text(r.message),
          const SizedBox(height: 6),
          Text(
            '${strings.text(r.role == 'admin' ? 'Business admin' : 'Customer')}'
            '${r.email.isEmpty ? '' : ' - ${r.email}'}'
            '${_when(r.createdAt).isEmpty ? '' : ' - ${_when(r.createdAt)}'}',
            style: TextStyle(
              color: context.queueLessColors.muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: vm.setStatus,
            builder: (context, _) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in ReportStatus.values)
                  ChoiceChip(
                    label: Text(strings.text(s.label)),
                    selected: r.status == s,
                    showCheckmark: false,
                    selectedColor: context.queueLessColors.primary,
                    backgroundColor: context.queueLessColors.doneBackground,
                    labelStyle: TextStyle(
                      color: r.status == s
                          ? context.queueLessColors.onPrimary
                          : context.queueLessColors.doneForeground,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    onSelected: vm.setStatus.running || r.status == s
                        ? null
                        : (_) async {
                            await vm.setStatus.execute((r.id, s));
                            if (context.mounted) {
                              toastFailure(context, vm.setStatus.result);
                            }
                          },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _feedbackCard(BuildContext context, FeedbackEntry f) {
    final strings = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(
                  i <= f.rating ? Icons.star : Icons.star_border,
                  size: 20,
                  color: i <= f.rating
                      ? context.queueLessColors.waitingForeground
                      : context.queueLessColors.muted,
                ),
              const Spacer(),
              Text(
                _when(f.createdAt),
                style: TextStyle(
                  color: context.queueLessColors.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          if (f.message.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(f.message),
          ],
          const SizedBox(height: 6),
          Text(
            strings.text(f.role == 'admin' ? 'Business admin' : 'Customer'),
            style: TextStyle(
              color: context.queueLessColors.muted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportsAdminViewModel>();
    final strings = AppStrings.of(context);

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (_tab == 0) {
      body = vm.reports.isEmpty
          ? EmptyState(
              title: strings.text('No reports'),
              message: strings.text('Nothing has been reported yet.'),
            )
          : ListView.separated(
              itemCount: vm.reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _report(context, vm, vm.reports[i]),
            );
    } else {
      final avg = vm.averageRating;
      body = vm.feedback.isEmpty
          ? EmptyState(
              title: strings.text('No feedback'),
              message: strings.text('No feedback has been sent yet.'),
            )
          : Column(
              children: [
                if (avg != null) ...[
                  HintLine(
                    strings
                        .text(
                          'Average rating {rating} from {count} {responses}.',
                        )
                        .replaceAll('{rating}', avg.toStringAsFixed(1))
                        .replaceAll('{count}', '${vm.feedback.length}')
                        .replaceAll(
                          '{responses}',
                          strings.text(
                            vm.feedback.length == 1 ? 'response' : 'responses',
                          ),
                        ),
                  ),
                  const SizedBox(height: 12),
                ],
                Expanded(
                  child: ListView.separated(
                    itemCount: vm.feedback.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) =>
                        _feedbackCard(context, vm.feedback[i]),
                  ),
                ),
              ],
            );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('Reports'),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              Text(
                strings
                    .text('{count} not fixed yet')
                    .replaceAll('{count}', '${vm.openCount}'),
                style: TextStyle(color: context.queueLessColors.muted),
              ),
              const SizedBox(height: 16),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(strings.text('Reports'))),
                  ButtonSegment(
                    value: 1,
                    label: Text(strings.text('Feedback')),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
              const SizedBox(height: 16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
