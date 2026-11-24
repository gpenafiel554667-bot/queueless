import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/report.dart';

StatusTag reportStatusTag(ReportStatus s) => switch (s) {
      ReportStatus.sent =>
        StatusTag(s.label, const Color(0xFFE0E8FF), const Color(0xFF1B3FCC)),
      ReportStatus.inReview =>
        StatusTag(s.label, AppColors.waitingBg, AppColors.waitingFg),
      ReportStatus.fixed =>
        StatusTag(s.label, AppColors.calledBg, AppColors.calledFg),
    };