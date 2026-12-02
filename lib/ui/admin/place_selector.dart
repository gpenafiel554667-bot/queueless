import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'admin_view_model.dart';

class PlaceSelector extends StatelessWidget {
  const PlaceSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in vm.places)
          ChoiceChip(
            label: Text(p.name),
            selected: vm.selectedId == p.id,
            showCheckmark: false,
            selectedColor: context.queueLessColors.primary,
            backgroundColor: context.queueLessColors.doneBackground,
            labelStyle: TextStyle(
              color: vm.selectedId == p.id
                  ? context.queueLessColors.onPrimary
                  : context.queueLessColors.doneForeground,
              fontWeight: FontWeight.w700,
            ),
            side: BorderSide.none,
            shape: const StadiumBorder(),
            onSelected: (_) => vm.select(p.id),
          ),
      ],
    );
  }
}
