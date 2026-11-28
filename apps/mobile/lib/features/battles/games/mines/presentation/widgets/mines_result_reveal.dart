import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One revealed mine from `RoundEnded.reveal`.
class RevealMine {
  const RevealMine({
    required this.name,
    required this.auto,
    required this.exploded,
  });

  final String name;
  final bool auto;
  final bool exploded;
}

/// Parses `reveal['mines']` into participantId -> mines list.
Map<String, List<RevealMine>> readMinesRevealGroups(
  Map<String, Object?> reveal,
) {
  final raw = reveal['mines'];
  if (raw is! List) return const {};
  final out = <String, List<RevealMine>>{};
  for (final group in raw) {
    if (group is! Map) continue;
    final id = group['participantId'];
    final list = group['mines'];
    if (id is! String || list is! List) continue;
    out[id] = [for (final item in list) ?_revealMineFromJson(item)];
  }
  return out;
}

/// Parses `reveal['sampleAnswers']` into display names.
List<String> readMinesSampleNames(Map<String, Object?> reveal) {
  final raw = reveal['sampleAnswers'];
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map && item['name'] is String) item['name'] as String,
  ];
}

/// One player's revealed mines section inside `MinesResultView`.
class MinesRevealGroup extends StatelessWidget {
  const MinesRevealGroup({
    required this.title,
    required this.titleColor,
    required this.mines,
    required this.accent,
    super.key,
  });

  final String title;
  final Color titleColor;
  final List<RevealMine> mines;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.matchText.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final mine in mines)
              _MineChip(mine: mine, accent: accent, l10n: l10n),
          ],
        ),
      ],
    );
  }
}

class _MineChip extends StatelessWidget {
  const _MineChip({
    required this.mine,
    required this.accent,
    required this.l10n,
  });

  final RevealMine mine;
  final Color accent;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final (bg, edge, fg, tag) = mine.exploded
        ? (
            NightMatchColors.wrong.withValues(alpha: 0.16),
            NightMatchColors.wrong.withValues(alpha: 0.55),
            NightMatchColors.wrong,
            l10n.minesResultMineTagExploded,
          )
        : mine.auto
        ? (
            NightMatchColors.raised,
            accent.withValues(alpha: 0.45),
            NightMatchColors.ink,
            l10n.minesResultMineTagAuto,
          )
        : (
            accent.withValues(alpha: 0.12),
            accent.withValues(alpha: 0.45),
            accent,
            l10n.minesResultMineTagIntact,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: edge),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mine.name,
              style: context.matchText.caption.copyWith(
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              tag,
              style: context.matchText.caption.copyWith(
                fontSize: 10,
                color: fg.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One mine from the reveal JSON, or null when its player name is missing.
RevealMine? _revealMineFromJson(Object? item) {
  if (item is! Map) return null;
  final player = item['player'];
  if (player is! Map || player['name'] is! String) return null;
  return RevealMine(
    name: player['name'] as String,
    auto: item['auto'] == true,
    exploded: item['exploded'] == true,
  );
}
