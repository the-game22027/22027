import 'package:flutter/widgets.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The [BattleBar] of the battle as the server last described it: the two players and their
/// points, the current game and round, and the segment dots.
class BattleBarOfState extends StatelessWidget {
  const BattleBarOfState({required this.battle, this.roundLabel, super.key});

  final BattleState battle;

  /// Replaces the round or segment number, for a phase before round 1 ("مين يبدأ؟").
  final String? roundLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    BattleBarSide sideOf(BattlePlayer? player) => BattleBarSide(
      initials: findInitialsOfName(player?.displayName ?? ''),
      name: player?.displayName ?? '',
      score: player == null ? 0 : battle.scores[player.participantId] ?? 0,
      isBot: player?.kind == BattlePlayerKind.bot,
    );
    final roundNo = battle.currentRound?.roundNo;
    return BattleBar(
      me: sideOf(findMyPlayer(battle)).withName(l10n.battleYou),
      rival: sideOf(findRivalPlayer(battle)),
      gameName: describeGameGuide(battle.gameType, l10n).name,
      roundLabel:
          roundLabel ??
          (roundNo == null
              ? l10n.battleSegmentNumber(battle.currentSegmentNo)
              : l10n.battleRoundNumber(roundNo)),
      segmentCount: battle.segments.isEmpty ? 1 : battle.segments.length,
      segmentNo: battle.currentSegmentNo,
    );
  }
}

extension on BattleBarSide {
  BattleBarSide withName(String name) =>
      BattleBarSide(initials: initials, name: name, score: score, isBot: isBot);
}
