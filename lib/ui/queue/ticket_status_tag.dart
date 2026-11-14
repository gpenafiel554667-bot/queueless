import '../../core/theme/app_theme.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';

StatusTag ticketStatusTag(TicketStatus s) => switch (s) {
      TicketStatus.waiting => const StatusTag(
          'Waiting', AppColors.waitingBg, AppColors.waitingFg),
      TicketStatus.called =>
        const StatusTag('Called', AppColors.calledBg, AppColors.calledFg),
      TicketStatus.done =>
        const StatusTag('Done', AppColors.doneBg, AppColors.doneFg),
      TicketStatus.skipped => const StatusTag(
          'Skipped', AppColors.skippedBg, AppColors.skippedFg),
      TicketStatus.removed =>
        const StatusTag('Left', AppColors.doneBg, AppColors.doneFg),
    };