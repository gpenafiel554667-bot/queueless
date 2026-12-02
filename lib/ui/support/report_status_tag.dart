import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/report.dart';

StatusTag reportStatusTag(ReportStatus s, {AppStrings? strings}) => switch (s) {
  ReportStatus.sent => StatusTag(
    strings?.text(s.label) ?? s.label,
    const Color(0xFFE0E8FF),
    const Color(0xFF1B3FCC),
  ),
  ReportStatus.inReview => StatusTag(
    strings?.text(s.label) ?? s.label,
    AppColors.waitingBg,
    AppColors.waitingFg,
  ),
  ReportStatus.fixed => StatusTag(
    strings?.text(s.label) ?? s.label,
    AppColors.calledBg,
    AppColors.calledFg,
  ),
};
