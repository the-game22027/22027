import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/count_up_number.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Who got the round, on one line (`games-ux-pass.md` §2.4, §2.8): «صح!» bouncing in with my
/// points counting up, the rival's avatar with «جابها!» and their name under it, or nobody.
class BuzzerRoundHeadline extends StatelessWidget {
  const BuzzerRoundHeadline({
    required this.battle,
    required this.moment,
    this.isAnimated = true,
    super.key,
  });

  final BattleState battle;
  final BuzzerRoundOver moment;

  /// False when this result was already shown once: no bounce and no count again.
  final bool isAnimated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = moment.result;
    final me = battle.youParticipantId;
    final winner = battle.players
        .where(
          (player) =>
              player.participantId != me &&
              result.winnerParticipantIds.contains(player.participantId),
        )
        .firstOrNull;
    return Semantics(
      liveRegion: true,
      child: switch ((moment.didIWin, winner)) {
        (true, _) => Column(
          children: [
            PopIn(
              fromScale: 0.7,
              overshootScale: 1.1,
              duration: const Duration(milliseconds: 420),
              isAnimated: isAnimated,
              child: Text(
                l10n.battleBuzzerRight,
                style: context.matchText.headline.copyWith(
                  fontSize: 52,
                  color: NightMatchColors.right,
                ),
              ),
            ),
            CountUpNumber(
              value: result.pointsByParticipant[me] ?? 0,
              prefix: '+',
              isAnimated: isAnimated,
              style: context.matchText.digits.copyWith(
                fontSize: 28,
                color: NightMatchColors.accent,
              ),
            ),
          ],
        ),
        (false, final rival?) => _RivalGotIt(rival: rival),
        _ => Text(
          l10n.battleBuzzerNobodyGotIt,
          textAlign: TextAlign.center,
          style: context.matchText.headline.copyWith(
            fontSize: 48,
            color: NightMatchColors.muted,
          ),
        ),
      },
    );
  }
}

class _RivalGotIt extends StatelessWidget {
  const _RivalGotIt({required this.rival});

  final BattlePlayer rival;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        PlayerAvatar(
          initials: findInitialsOfName(rival.displayName),
          avatarUrl: rival.avatarUrl,
          size: 52,
        ),
        const SizedBox(width: MatchSpacing.medium),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).battleBuzzerGotItShort,
                style: context.matchText.headline.copyWith(
                  fontSize: 40,
                  height: 1.1,
                  color: NightMatchColors.rival,
                ),
              ),
              Text(
                rival.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.label.copyWith(fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
