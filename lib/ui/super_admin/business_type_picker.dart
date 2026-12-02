import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../domain/business_types.dart';

/// Chips for the common business types, plus "Other" to type any business.
class BusinessTypePicker extends StatefulWidget {
  const BusinessTypePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<BusinessTypePicker> createState() => _BusinessTypePickerState();
}

class _BusinessTypePickerState extends State<BusinessTypePicker> {
  late bool _other =
      widget.value.trim().isNotEmpty &&
      !BusinessTypes.isSuggestion(widget.value);
  late final _ctrl = TextEditingController(text: _other ? widget.value : '');

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      if (_other) widget.onChanged(_ctrl.text);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    selectedColor: context.queueLessColors.primary,
    backgroundColor: context.queueLessColors.doneBackground,
    labelStyle: TextStyle(
      color: selected
          ? context.queueLessColors.onPrimary
          : context.queueLessColors.doneForeground,
      fontWeight: FontWeight.w700,
    ),
    side: BorderSide.none,
    shape: const StadiumBorder(),
    onSelected: (_) => onTap(),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final current = widget.value.trim().toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in BusinessTypes.suggestions)
              _chip(s, !_other && current == s.toLowerCase(), () {
                setState(() => _other = false);
                widget.onChanged(s);
              }),
            _chip(strings.text('Other'), _other, () {
              setState(() => _other = true);
              widget.onChanged(_ctrl.text);
            }),
          ],
        ),
        if (_other) ...[
          const SizedBox(height: 16),
          AppTextField(
            label: strings.text(
              'Type of business (for example Pharmacy, Restaurant)',
            ),
            controller: _ctrl,
          ),
        ],
      ],
    );
  }
}
