import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/segmented_tabs.dart';
import 'package:the_game/features/settings/domain/models/app_language_option.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Pill segmented language selector (`Settings.dc.html`), preserving stable `language-<code>` keys.
class LanguageSegmentedControl extends StatelessWidget {
  const LanguageSegmentedControl({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final AppLanguageOption selected;
  final ValueChanged<AppLanguageOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedTabs<AppLanguageOption>(
      selected: selected,
      onSelected: onSelected,
      optionKeyBuilder: (language) => Key('language-${language.code}'),
      options: [
        for (final language in AppLanguageOption.values)
          (
            language,
            switch (language) {
              AppLanguageOption.arabic => l10n.settingsLanguageArabic,
              AppLanguageOption.english => l10n.settingsLanguageEnglish,
            },
          ),
      ],
    );
  }
}
