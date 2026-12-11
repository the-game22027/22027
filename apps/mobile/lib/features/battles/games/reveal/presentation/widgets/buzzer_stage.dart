import 'package:flutter/material.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_feedback.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_button.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_stamp.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_worth_pill.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The lower half of a live round: the buzzer with its line, or my stamp once the server gave
/// me the buzz. The buzzer keeps one place in the tree for the whole round, so a press that
/// loses the race can still shake it.
class BuzzerStage extends StatelessWidget {
  const BuzzerStage({
    required this.battle,
    required this.moment,
    required this.pressStatus,
    required this.onBuzz,
    super.key,
  });

  final BattleState battle;
  final BuzzerMoment moment;
  final BuzzPressStatus pressStatus;
  final VoidCallback? onBuzz;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasLostTheRace = pressStatus == BuzzPressStatus.lostTheRace;
    final buzzTaker = hasLostTheRace ? _findNameOfBuzzTaker() : null;
    BuzzerButton buzzer({String? hint, bool canBuzz = false}) => BuzzerButton(
      hint: hint,
      alert: buzzTaker == null ? null : l10n.battleBuzzerTooLate(buzzTaker),
      onBuzz: canBuzz && !hasLostTheRace ? onBuzz : null,
      isWaitingForServer: pressStatus == BuzzPressStatus.waitingForServer,
      hasLostTheRace: hasLostTheRace,
    );
    final (button, worthUnder) = switch (moment) {
      // After the rival's mistake: the buzzer first, then what a right answer is worth now.
      BuzzerRevealing(:final round, rivalWrongAnswer: _?) => (
        buzzer(canBuzz: true),
        round.pointsIfCorrect,
      ),
      BuzzerRevealing() => (
        buzzer(hint: l10n.battleBuzzerRule, canBuzz: true),
        null,
      ),
      BuzzerRivalAnswering() => (buzzer(hint: l10n.battleBuzzerWaitHint), null),
      _ => (buzzer(hint: l10n.battleBuzzerLockedHint), null),
    };
    final stage = switch (moment) {
      BuzzerAnswering(:final round) => BuzzerStamp(
        key: ValueKey('buzzer-stamp-${round.roundNo}'),
        points: round.pointsIfCorrect,
      ),
      _ => Column(
        key: const ValueKey('buzzer'),
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          if (worthUnder != null) BuzzerWorthPill(points: worthUnder),
        ],
      ),
    };
    return AnimatedSwitcher(
      duration: findMotionDuration(context, const Duration(milliseconds: 200)),
      child: stage,
    );
  }

  /// Who took the buzz from me: the holder the server named, or in a duel the only rival
  /// (`BUZZ_TAKEN` can arrive before their `round:buzzed`).
  String? _findNameOfBuzzTaker() {
    final me = battle.youParticipantId;
    final holder = findLiveRound(moment)?.buzzHolderParticipantId;
    if (holder != null && holder != me) {
      return battle.findPlayer(holder)?.displayName;
    }
    final others = [
      for (final player in battle.players)
        if (player.participantId != me) player,
    ];
    return others.length == 1 ? others.single.displayName : null;
  }
}
