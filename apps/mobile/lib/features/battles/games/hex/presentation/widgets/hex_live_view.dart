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
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, serverNow) {
      final l10n = AppLocalizations.of(context);
      final youId = battle.youParticipantId;
      final rivalName = findRivalPlayer(battle)?.displayName ?? '';
      final status = HexLiveStatus.of(round, youId, isClearMode, serverNow);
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
        world: HexFieldWorld(
          mode: status.worldMode,
          presence: WorldPresence.faint,
        ),
        bar: BattleBarOfState(
          battle: battle,
          roundLabel: segment == null
              ? null
              : l10n.hexRoundLabel(round.roundNo, segment.roundCount),
        ),
        body: SingleChildScrollView(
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
                config['pickMs'] is num ? (config['pickMs'] as num) ~/ 1000 : 0,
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
                serverNow: serverNow,
                isClearMode: isClearMode,
                onToggleClear: onToggleClear,
                notice: notice,
              ),
            ],
          ),
        ),
        answerBar: !status.isRacing
            ? null
            : status.myLockSeconds > 0
            ? HexLockedBar(
                secondsLeft: status.myLockSeconds,
                share: lockMs <= 0 ? 0 : status.myLockSeconds * 1000 / lockMs,
                rivalName: rivalName,
              )
            : AnswerBar(
                prompt: l10n.hexBarPrompt(letter),
                placeholder: l10n.hexBarPlaceholder(letter),
                sendLabel: l10n.hexBarSend,
                accent: NightMatchColors.accent,
                deadline: round.deadline,
                totalTime: answerMs is num
                    ? Duration(milliseconds: answerMs.toInt())
                    : null,
                onSubmitted: onAnswer,
              ),
      );
    },
  );
}
