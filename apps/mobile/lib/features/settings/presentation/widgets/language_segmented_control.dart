import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.tiny),
        child: Row(
          children: [
            for (final language in AppLanguageOption.values)
              Expanded(
                child: _LanguageOptionPill(
                  optionKey: Key('language-${language.code}'),
                  label: switch (language) {
                    AppLanguageOption.arabic => l10n.settingsLanguageArabic,
                    AppLanguageOption.english => l10n.settingsLanguageEnglish,
                  },
                  isSelected: language == selected,
                  onTap: () => onSelected(language),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOptionPill extends StatelessWidget {
  const _LanguageOptionPill({
    required this.optionKey,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Key optionKey;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    button: true,
    child: Material(
      color: isSelected ? NightMatchColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      child: InkWell(
        key: optionKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Center(
            child: Text(
              label,
              style: context.matchText.label.copyWith(
                color: isSelected
                    ? NightMatchColors.onAccent
                    : NightMatchColors.muted,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
