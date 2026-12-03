import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The match score as place points over the segments (`08` §19.2): me in accent, them in orange.
class FinalScore extends StatelessWidget {
  const FinalScore({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final rival = findRivalPlayer(battle);
    Widget side(int score, String name, Color color) => Column(
      children: [
        Text(
          '$score',
          style: context.matchText.digits.copyWith(fontSize: 56, color: color),
        ),
        Text(name, style: context.matchText.caption),
      ],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        side(
          battle.placePointsOf(battle.youParticipantId),
          AppLocalizations.of(context).battleYou,
          NightMatchColors.accent,
        ),
        const SizedBox(width: MatchSpacing.large),
        Text(
          '-',
          style: context.matchText.digits.copyWith(
            fontSize: 32,
            color: NightMatchColors.disabled,
          ),
        ),
        const SizedBox(width: MatchSpacing.large),
        side(
          rival == null ? 0 : battle.placePointsOf(rival.participantId),
          rival?.displayName ?? '',
          NightMatchColors.rival,
        ),
      ],
    );
  }
}
