import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';

StatusTag ticketStatusTag(
  BuildContext context,
  TicketStatus s, {
  AppStrings? strings,
}) {
  String label(String english) => strings?.text(english) ?? english;

  return switch (s) {
    TicketStatus.waiting => StatusTag(
      label('Waiting'),
      context.queueLessColors.waitingBackground,
      context.queueLessColors.waitingForeground,
    ),
    TicketStatus.called => StatusTag(
      label('Called'),
      context.queueLessColors.calledBackground,
      context.queueLessColors.calledForeground,
    ),
    TicketStatus.done => StatusTag(
      label('Done'),
      context.queueLessColors.doneBackground,
      context.queueLessColors.doneForeground,
    ),
    TicketStatus.skipped => StatusTag(
      label('Skipped'),
      context.queueLessColors.dangerSoft,
      context.queueLessColors.danger,
    ),
    TicketStatus.removed => StatusTag(
      label('Left'),
      context.queueLessColors.doneBackground,
      context.queueLessColors.doneForeground,
    ),
  };
}
