import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_star_dialog.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Pre-match intro screen (`design/preview/project/MeenIntro.dc.html`).
class MeenIntroView extends StatelessWidget {
  const MeenIntroView({
    required this.battle,
    required this.onStartPick,
    this.roomCode,
    this.flipSeconds = 5,
    this.wrongLockSeconds = 4,
    this.starAt = 15,
    super.key,
  });

  final BattleState battle;
  final String? roomCode;
  final int flipSeconds;
  final int wrongLockSeconds;
  final int starAt;
  final VoidCallback onStartPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      ('1', l10n.whoHoldsIntroStep1Lead, l10n.whoHoldsIntroStep1Body),
      ('2', l10n.whoHoldsIntroStep2Lead, l10n.whoHoldsIntroStep2Body),
      ('3', l10n.whoHoldsIntroStep3Lead, l10n.whoHoldsIntroStep3Body),
    ];
    final points = [
      (l10n.whoHoldsIntroPointNamed, '\u200E+3', NightMatchColors.right),
      (l10n.whoHoldsIntroPointSurvived, '\u200E+2', NightMatchColors.right),
      (
        l10n.whoHoldsIntroPointWrong,
        l10n.whoHoldsIntroPointWrongValue(wrongLockSeconds),
        NightMatchColors.wrong,
      ),
      (l10n.whoHoldsIntroPointStar(starAt), '', NightMatchColors.yellowCard),
    ];

    return BattleScaffold(
      world: const MeenWorld(mode: MeenMode.calm),
      bar: RoomBar(
        gameName: l10n.playWhoHoldsName,
        roundLabel: l10n.whoHoldsIntroRoundLabel,
        roomCode: roomCode,
        seats: buildMeenRoomBarSeats(battle, youLabel: l10n.battleYou),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 20),
        children: [
          Text(
            l10n.playWhoHoldsName,
            textAlign: TextAlign.center,
            style: context.matchText.headlineLarge.copyWith(fontSize: 54),
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            l10n.playWhoHoldsTagline,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 15),
          ),
          const SizedBox(height: MatchSpacing.large),
          Container(
            padding: const EdgeInsets.all(MatchSpacing.large),
            decoration: BoxDecoration(
              color: NightMatchColors.card,
              borderRadius: BorderRadius.circular(MatchRadius.large),
              border: Border.all(color: NightMatchColors.faintLine),
            ),
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: NightMatchColors.raisedHigh,
                        ),
                        child: Text(
                          steps[i].$1,
                          style: context.matchText.digits.copyWith(
                            fontSize: 14,
                            color: NightMatchColors.yellowCard,
                          ),
                        ),
                      ),
                      const SizedBox(width: MatchSpacing.medium),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${steps[i].$2} ',
                                style: context.matchText.label.copyWith(
                                  color: NightMatchColors.yellowCard,
                                ),
                              ),
                              TextSpan(
                                text: steps[i].$3,
                                style: context.matchText.body.copyWith(
                                  fontSize: 14,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: MatchSpacing.large),
          Row(
            children: [
              for (var i = 0; i < points.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: NightMatchColors.raised,
                      borderRadius: BorderRadius.circular(MatchRadius.medium),
                      border: Border.all(color: NightMatchColors.faintLine),
                    ),
                    child: Column(
                      children: [
                        Text(
                          points[i].$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.matchText.caption.copyWith(
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (points[i].$2.isEmpty)
                          const MeenStarMark(size: 22)
                        else
                          Text(
                            points[i].$2,
                            style: context.matchText.digits.copyWith(
                              fontSize: 20,
                              color: points[i].$3,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: MatchSpacing.medium),
          Text(
            l10n.whoHoldsIntroFootnote(flipSeconds, wrongLockSeconds, starAt),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12.5),
          ),
        ],
      ),
      answerBar: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.extraLarge,
          MatchSpacing.small,
          MatchSpacing.extraLarge,
          MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
        ),
        child: AccentButton(
          label: l10n.whoHoldsIntroStartButton,
          onPressed: onStartPick,
        ),
      ),
    );
  }
}
