import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/report.dart';

StatusTag reportStatusTag(
  BuildContext context,
  ReportStatus s, {
  AppStrings? strings,
}) => switch (s) {
  ReportStatus.sent => StatusTag(
    strings?.text(s.label) ?? s.label,
    context.queueLessColors.primarySoft,
    context.queueLessColors.primaryDark,
  ),
  ReportStatus.inReview => StatusTag(
    strings?.text(s.label) ?? s.label,
    context.queueLessColors.waitingBackground,
    context.queueLessColors.waitingForeground,
  ),
  ReportStatus.fixed => StatusTag(
    strings?.text(s.label) ?? s.label,
    context.queueLessColors.calledBackground,
    context.queueLessColors.calledForeground,
  ),
};
