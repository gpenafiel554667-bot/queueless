import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import 'language_view_model.dart';

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageViewModel>();
    final strings = AppStrings.of(context);

    return PopupMenuButton<AppLanguage>(
      enabled: language.loaded && !language.saving,
      tooltip: strings.text('Language'),
      icon: const Icon(Icons.language),
      onSelected: language.setLanguage,
      itemBuilder: (context) => [
        for (final option in AppLanguage.values)
          PopupMenuItem<AppLanguage>(
            value: option,
            child: Row(
              children: [
                Expanded(child: Text(option.label)),
                if (option == language.language)
                  const Icon(Icons.check, size: 18),
              ],
            ),
          ),
      ],
    );
  }
}
