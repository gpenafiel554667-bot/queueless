import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3E7EF)),
      );

  Widget _report(BuildContext context, ReportsAdminViewModel vm, Report r) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: _card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(r.category.label,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              reportStatusTag(r.status),
            ]),
            const SizedBox(height: 6),
            Text(r.message),
            const SizedBox(height: 6),
            Text(
              '${r.role == 'admin' ? 'Business admin' : 'Customer'}'
              '${r.email.isEmpty ? '' : ' - ${r.email}'}'
              '${_when(r.createdAt).isEmpty ? '' : ' - ${_when(r.createdAt)}'}',
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: vm.setStatus,
              builder: (context, _) =>
                  Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in ReportStatus.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: r.status == s,
                    showCheckmark: false,
                    selectedColor: AppColors.blue,
                    backgroundColor: const Color(0xFFE8EBF1),
                    labelStyle: TextStyle(
                      color: r.status == s ? Colors.white : AppColors.doneFg,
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
              ]),
            ),
          ],
        ),
      );

  Widget _feedbackCard(FeedbackEntry f) => Container(
        padding: const EdgeInsets.all(16),
        decoration: _card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              for (var i = 1; i <= 5; i++)
                Icon(i <= f.rating ? Icons.star : Icons.star_border,
                    size: 20,
                    color:
                        i <= f.rating ? AppColors.waitingFg : AppColors.muted),
              const Spacer(),
              Text(_when(f.createdAt),
                  style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
            if (f.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(f.message),
            ],
            const SizedBox(height: 6),
            Text(f.role == 'admin' ? 'Business admin' : 'Customer',
                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportsAdminViewModel>();

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(title: 'Something went wrong', message: vm.error!);
    } else if (_tab == 0) {
      body = vm.reports.isEmpty
          ? const EmptyState(
              title: 'No reports', message: 'Nothing has been reported yet.')
          : ListView.separated(
              itemCount: vm.reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _report(context, vm, vm.reports[i]),
            );
    } else {
      final avg = vm.averageRating;
      body = vm.feedback.isEmpty
          ? const EmptyState(
              title: 'No feedback', message: 'No feedback has been sent yet.')
          : Column(children: [
              if (avg != null) ...[
                HintLine(
                    'Average rating ${avg.toStringAsFixed(1)} from ${vm.feedback.length} ${vm.feedback.length == 1 ? 'response' : 'responses'}.'),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: ListView.separated(
                  itemCount: vm.feedback.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _feedbackCard(vm.feedback[i]),
                ),
              ),
            ]);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Reports',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              Text('${vm.openCount} not fixed yet',
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Reports')),
                  ButtonSegment(value: 1, label: Text('Feedback')),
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