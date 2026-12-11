import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_outcome_card.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_pick_cards.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_race_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Under the board in `HexPlay`: the last race's outcome during the next pick, then your pick,
/// the rival's pick, or the race on the picked cell.
class HexTurnPanel extends StatelessWidget {
  const HexTurnPanel({
    required this.battle,
    required this.round,
    required this.isMyLocked,
    required this.rivalLockSeconds,
    required this.isClearMode,
    required this.onToggleClear,
    this.notice,
    super.key,
  });

  final BattleState battle;
  final HexRound round;
  final bool isMyLocked;
  final int rivalLockSeconds;
  final bool isClearMode;
  final VoidCallback onToggleClear;

  /// About your own last answer (a wrong letter or a wrong name); it wins over the race's own.
  final HexNotice? notice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalId = rival?.participantId ?? '';
    final rivalName = rival?.displayName ?? '';
    final config = battle.publicConfig;
    final answerMs = config['answerMs'];
    final clear = config['clear'];
    final clearsLeft = round.clearsLeft[youId] ?? 0;
    final clearsPerBattle = clear is Map && clear['usesPerBattle'] is num
        ? (clear['usesPerBattle'] as num).toInt()
        : clearsLeft;
    final isPicking = round.phase == HexPhase.picking;
    final isMyPick = isPicking && round.turnParticipantId == youId;
    final last = round.lastRace;
    final outcome = last == null
        ? null
        : HexOutcomeCard(
            outcome: last,
            letter: round.board[last.cell],
            otherNames: round.lastRightNames,
            youId: youId,
            rivalName: rivalName,
            answerSeconds: answerMs is num ? answerMs ~/ 1000 : 0,
          );
    final racingCell = round.racingCell;
    if (round.phase == HexPhase.racing && racingCell != null) {
      final letter = round.letter ?? round.board[racingCell];
      final byYou = round.turnParticipantId == youId;
      final raceNotice = round.wasRaceCleared
          ? HexNotice(
              byYou
                  ? l10n.hexNoticeYouCleared(rivalName)
                  : l10n.hexNoticeRivalCleared(rivalName),
              HexNoticeTone.clear,
              badge: l10n.hexBadgeClear,
            )
          : round.wasRacePickedByServer
          ? HexNotice(
              l10n.hexNoticeAuto,
              HexNoticeTone.info,
              badge: l10n.hexBadgeAuto,
            )
          : null;
      return HexRaceCard(
        letter: letter,
        subLabel: round.wasRaceCleared
            ? l10n.hexRaceCleared(letter)
            : l10n.hexRaceLetter(letter),
        question: round.question ?? '',
        isLocked: isMyLocked,
        isCleared: round.wasRaceCleared,
        notice: notice ?? raceNotice,
        rivalLockLine: rivalLockSeconds > 0
            ? l10n.hexRivalLocked(rivalName, rivalLockSeconds)
            : null,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?outcome,
        if (outcome != null && isPicking)
          const SizedBox(height: MatchSpacing.small),
        if (isMyPick)
          HexMyPickCard(
            rivalName: rivalName,
            isWestEast: round.sides[youId] != HexSide.northSouth,
            isClearMode: isClearMode,
            myClearsLeft: clearsLeft,
            rivalClearsLeft: round.clearsLeft[rivalId] ?? 0,
            clearsPerBattle: clearsPerBattle,
            canClear: clearsLeft > 0 && round.owners.contains(rivalId),
            myCells: round.owners.where((owner) => owner == youId).length,
            rivalCells: round.owners.where((owner) => owner == rivalId).length,
            onToggleClear: onToggleClear,
          )
        else if (isPicking)
          HexRivalPickCard(rivalName: rivalName),
      ],
    );
  }
}
