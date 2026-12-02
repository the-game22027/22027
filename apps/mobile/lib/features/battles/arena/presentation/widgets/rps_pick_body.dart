import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/rps_choice_card.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Picking a throw (artboard `GridRps`): the time left on the server clock, three cards, and the
/// rival picking. A tap sends the pick once; the picked card stays lit and the others rest. No
/// event says whether the rival picked, so the line under the cards always says they are picking.
class RpsPickBody extends ConsumerWidget {
  const RpsPickBody({
    required this.duel,
    required this.deadline,
    required this.rivalName,
    super.key,
  });

  final FirstMoverDuel duel;
  final DateTime deadline;
  final String rivalName;

  static const _choices = [
    RockPaperScissorsChoice.rock,
    RockPaperScissorsChoice.paper,
    RockPaperScissorsChoice.scissors,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = context.matchText;
    final picked = duel.hasPicked ? duel.myChoice : null;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.extraLarge,
      ),
      child: Column(
        children: [
          const SizedBox(height: 48),
          Text(
            l10n.rpsTitle,
            textAlign: TextAlign.center,
            style: text.headline.copyWith(fontSize: 40, height: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.rpsSubtitle,
            textAlign: TextAlign.center,
            style: text.body.copyWith(
              fontSize: 17,
              height: 1.6,
              color: NightMatchColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          ServerClockTicker(
            builder: (context, serverNow) => Text(
              formatClock(countSecondsLeft(deadline, serverNow)),
              style: text.digits.copyWith(
                fontSize: 32,
                color: NightMatchColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 72),
          Row(
            children: [
              for (final choice in _choices) ...[
                if (choice != _choices.first) const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 150,
                    child: RpsChoiceCard(
                      choice: choice,
                      isLit: picked == choice,
                      onTap: duel.hasPicked
                          ? null
                          : () => unawaited(
                              ref
                                  .read(battleSessionProvider.notifier)
                                  .pickRockPaperScissors(choice),
                            ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 30),
          _RivalPickingChip(label: l10n.rpsRivalPicking(rivalName)),
          const SizedBox(height: 10),
          Text(
            l10n.rpsHiddenNote,
            textAlign: TextAlign.center,
            style: text.caption.copyWith(
              fontSize: 13,
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RivalPickingChip extends StatelessWidget {
  const _RivalPickingChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 12,
          vertical: 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.rival,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(dimension: 6),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: context.matchText.caption.copyWith(
                fontSize: 13,
                color: NightMatchColors.rival,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
