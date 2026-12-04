import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_star_mark.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

export 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_star_mark.dart';

/// Star celebration modal on `MeenPlay` (`MeenPlay.dc.html` `state="star"`).
class MeenStarDialog extends StatelessWidget {
  const MeenStarDialog({
    required this.battle,
    required this.round,
    required this.moment,
    required this.onContinue,
    super.key,
  });

  final BattleState battle;
  final WhoHoldsRound round;
  final WhoHoldsStarMoment moment;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMe = moment.participantId == battle.youParticipantId;
    final winnerName = meenParticipantName(
      battle,
      moment.participantId,
      l10n.battleYou,
    );
    final players = meenOrderedPlayers(battle);

    return Material(
      type: MaterialType.transparency,
      child: ColoredBox(
        color: NightMatchColors.pitchNight.withValues(alpha: 0.82),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MatchSpacing.extraLarge,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
              decoration: BoxDecoration(
                color: NightMatchColors.card,
                borderRadius: BorderRadius.circular(MatchRadius.card),
                border: Border.all(
                  color: NightMatchColors.yellowCard,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MeenStarMark(size: 64),
                  const SizedBox(height: MatchSpacing.small),
                  Text(
                    isMe
                        ? l10n.whoHoldsPlayStarTitleYou(round.starAt)
                        : l10n.whoHoldsPlayStarTitleOther(
                            winnerName,
                            round.starAt,
                          ),
                    textAlign: TextAlign.center,
                    style: context.matchText.headline.copyWith(
                      fontSize: 32,
                      height: 1.1,
                      color: NightMatchColors.yellowCard,
                    ),
                  ),
                  const SizedBox(height: MatchSpacing.small),
                  Text(
                    l10n.whoHoldsPlayStarBody,
                    textAlign: TextAlign.center,
                    style: context.matchText.caption.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: MatchSpacing.medium),
                  Row(
                    children: [
                      for (var i = 0; i < players.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: NightMatchColors.raised,
                              borderRadius: BorderRadius.circular(
                                MatchSpacing.medium,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  players[i].participantId ==
                                          battle.youParticipantId
                                      ? l10n.battleYou
                                      : players[i].displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.matchText.caption.copyWith(
                                    fontSize: 11.5,
                                    color:
                                        players[i].participantId ==
                                            battle.youParticipantId
                                        ? NightMatchColors.accent
                                        : NightMatchColors.rival,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const MeenStarMark(size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${round.seatOf(players[i].participantId).stars}',
                                      style: context.matchText.digits.copyWith(
                                        fontSize: 18,
                                        color: NightMatchColors.yellowCard,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: MatchSpacing.medium),
                  AccentButton(
                    label: l10n.whoHoldsPlayStarContinue,
                    onPressed: onContinue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
