import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/ticket.dart';

StatusTag ticketStatusTag(TicketStatus s, {AppStrings? strings}) {
  String label(String english) => strings?.text(english) ?? english;

  return switch (s) {
    TicketStatus.waiting => StatusTag(
      label('Waiting'),
      AppColors.waitingBg,
      AppColors.waitingFg,
    ),
    TicketStatus.called => StatusTag(
      label('Called'),
      AppColors.calledBg,
      AppColors.calledFg,
    ),
    TicketStatus.done => StatusTag(
      label('Done'),
      AppColors.doneBg,
      AppColors.doneFg,
    ),
    TicketStatus.skipped => StatusTag(
      label('Skipped'),
      AppColors.skippedBg,
      AppColors.skippedFg,
    ),
    TicketStatus.removed => StatusTag(
      label('Left'),
      AppColors.doneBg,
      AppColors.doneFg,
    ),
  };
}
