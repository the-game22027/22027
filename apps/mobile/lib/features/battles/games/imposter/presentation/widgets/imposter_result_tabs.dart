import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_reveal.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The tabs of `ImposterResult`: one per finished round, with who the imposter was.
class ImposterResultTabs extends StatelessWidget {
  const ImposterResultTabs({
    required this.reveals,
    required this.shown,
    required this.youId,
    required this.nameOf,
    required this.onPick,
    super.key,
  });

  final List<ImposterReveal> reveals;
  final int shown;
  final String youId;
  final String Function(String participantId) nameOf;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final (index, reveal) in reveals.indexed) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(
            child: _Tab(
              title: l10n.imposterTabTitle(reveal.roundNo),
              line: reveal.imposterId == youId
                  ? l10n.imposterTabYou
                  : l10n.imposterTabImposter(nameOf(reveal.imposterId)),
              isShown: index == shown,
              onTap: () => onPick(index),
            ),
          ),
        ],
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.title,
    required this.line,
    required this.isShown,
    required this.onTap,
  });

  final String title;
  final String line;
  final bool isShown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isShown ? NightMatchColors.onAccent : NightMatchColors.ink;
    return Material(
      color: isShown ? NightMatchColors.accent : NightMatchColors.card,
      shape: const StadiumBorder(
        side: BorderSide(color: NightMatchColors.line),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: context.matchText.label.copyWith(
                  fontSize: 12,
                  color: color,
                ),
              ),
              Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.caption.copyWith(
                  fontSize: 10.5,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
