import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board_geometry.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_world.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_live_board.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_live_status.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_locked_bar.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_race_card.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_turn_panel.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A board being played (`HexPlay`: opening, your pick, clear mode, the rival's pick, the race,
/// a wrong letter, locked, and the cell just taken). Everything shown is the server's.
class HexLiveView extends StatelessWidget {
  const HexLiveView({
    required this.battle,
    required this.round,
    required this.isClearMode,
    required this.onToggleClear,
    required this.onCellTap,
    required this.onAnswer,
    this.notice,
    super.key,
  });

  final BattleState battle;
  final HexRound round;
  final bool isClearMode;
  final VoidCallback onToggleClear;

  /// Null while a pick is being sent.
  final ValueChanged<int>? onCellTap;
  final ValueChanged<String> onAnswer;
  final HexNotice? notice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalId = rival?.participantId ?? '';
    final rivalName = rival?.displayName ?? '';
    final myLock = round.lockedUntil[youId];
    final rivalLock = round.lockedUntil[rivalId];
    final isRacing = round.phase == HexPhase.racing && round.racingCell != null;
    int lockSeconds(DateTime? lock, DateTime now) =>
        lock == null ? 0 : countSecondsLeft(lock, now);
    final config = battle.publicConfig;
    final answerMs = config['answerMs'];
    final lockouts = config['lockoutMs'];
    final lockMs = lockouts is List && lockouts.isNotEmpty
        ? (lockouts.first as num).toDouble()
        : 0.0;
    final segment = battle.segments
        .where((each) => each.segmentNo == battle.currentSegmentNo)
        .firstOrNull;
    final letter = round.letter ?? '';
    return BattleScaffold(
      world: ServerClockSelector<HexFieldMode>(
        select: (now) =>
            HexLiveStatus.of(round, youId, isClearMode, now).worldMode,
        builder: (context, mode) =>
            HexFieldWorld(mode: mode, presence: WorldPresence.faint),
      ),
      bar: BattleBarOfState(
        battle: battle,
        roundLabel: segment == null
            ? null
            : l10n.hexRoundLabel(round.roundNo, segment.roundCount),
      ),
      body: ServerClockSelector<(int, int, int)>(
        select: (now) => (
          countSecondsLeft(round.deadline, now),
          lockSeconds(myLock, now),
          lockSeconds(rivalLock, now),
        ),
        builder: (context, clocks) {
          final (secondsLeft, myLockSeconds, rivalLockSeconds) = clocks;
          final status = HexLiveStatus.fromSeconds(
            round,
            youId,
            isClearMode,
            secondsLeft: secondsLeft,
            myLockSeconds: myLockSeconds,
          );
          return SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              0,
              MatchSpacing.screenGutter,
              MatchSpacing.medium,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                status.buildStrip(
                  context,
                  rivalName,
                  config['pickMs'] is num
                      ? (config['pickMs'] as num) ~/ 1000
                      : 0,
                ),
                const SizedBox(height: 6),
                HexLiveBoard(
                  round: round,
                  youId: youId,
                  rivalName: rivalName,
                  status: status,
                  isClearMode: isClearMode,
                  onCellTap: onCellTap,
                  geometry: HexBoardGeometry.play,
                ),
                const SizedBox(height: MatchSpacing.small),
                HexTurnPanel(
                  battle: battle,
                  round: round,
                  isMyLocked: myLockSeconds > 0,
                  rivalLockSeconds: rivalLockSeconds,
                  isClearMode: isClearMode,
                  onToggleClear: onToggleClear,
                  notice: notice,
                ),
              ],
            ),
          );
        },
      ),
      answerBar: !isRacing
          ? null
          : ServerClockSelector<int>(
              select: (now) => lockSeconds(myLock, now),
              builder: (context, myLockSeconds) {
                if (myLockSeconds > 0) {
                  return HexLockedBar(
                    secondsLeft: myLockSeconds,
                    share: lockMs <= 0 ? 0 : myLockSeconds * 1000 / lockMs,
                    rivalName: rivalName,
                  );
                }
                return AnswerBar(
                  prompt: l10n.hexBarPrompt(letter),
                  placeholder: l10n.hexBarPlaceholder(letter),
                  sendLabel: l10n.hexBarSend,
                  accent: NightMatchColors.accent,
                  deadline: round.deadline,
                  totalTime: answerMs is num
                      ? Duration(milliseconds: answerMs.toInt())
                      : null,
                  onSubmitted: onAnswer,
                );
              },
            ),
    );
  }
}
