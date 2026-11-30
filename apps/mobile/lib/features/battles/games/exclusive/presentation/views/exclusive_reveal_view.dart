import 'dart:async';

import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_config.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_reveal_footer.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_reveal_scores.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_row_labels.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_row_tile.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_seats.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/stage_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The reveal, row by row in the order the server sent (artboard `ExclusiveReveal`). The app
/// only plays what it was given: names, points and verdicts are the server's. Rows not reached
/// yet are dimmed, and the scores on the bar grow with each row.
class ExclusiveRevealView extends StatefulWidget {
  const ExclusiveRevealView({
    required this.battle,
    required this.reveal,
    required this.roundNo,
    this.roomCode,
    this.isPlayedLive = true,
    this.initialRevealedCount = 0,
    super.key,
  });

  final BattleState battle;
  final ExclusiveReveal reveal;
  final int roundNo;
  final String? roomCode;

  /// False for a reveal found in a snapshot (it came while the app was away): all rows show.
  final bool isPlayedLive;

  /// For golden tests: how many rows are already shown.
  final int initialRevealedCount;

  @override
  State<ExclusiveRevealView> createState() => _ExclusiveRevealViewState();
}

class _ExclusiveRevealViewState extends State<ExclusiveRevealView> {
  Timer? _timer;
  late int _revealedCount = widget.isPlayedLive
      ? widget.initialRevealedCount
      : widget.reveal.rows.length;

  List<ExclusiveRevealRow> get _rows => widget.reveal.rows;

  @override
  void initState() {
    super.initState();
    if (widget.isPlayedLive && _revealedCount < _rows.length) {
      final step =
          readExclusiveDuration(widget.battle.publicConfig, 'revealStepMs') ??
          defaultExclusiveRevealStep;
      _timer = Timer.periodic(step, (_) => _showNextRow());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showNextRow() {
    if (!mounted) return;
    setState(() => _revealedCount++);
    if (_revealedCount >= _rows.length) _timer?.cancel();
  }

  void _showAllRows() {
    _timer?.cancel();
    setState(() => _revealedCount = _rows.length);
  }

  StageMode _pickStageMode() {
    if (_revealedCount == 0) return StageMode.calm;
    return switch (_rows[_revealedCount - 1].kind) {
      ExclusiveRowKind.exclusive => StageMode.solo,
      ExclusiveRowKind.clash => StageMode.clash,
      _ => StageMode.calm,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battle = widget.battle;
    final isDone = _revealedCount >= _rows.length;
    final onStage = _revealedCount == 0
        ? <String>{}
        : _rows[_revealedCount - 1].participantIds.toSet();
    return BattleScaffold(
      world: StageWorld(mode: _pickStageMode(), presence: WorldPresence.faint),
      bar: RoomBar(
        gameName: l10n.playExclusiveName,
        roundLabel: describeExclusiveRound(battle, widget.roundNo, l10n),
        roomCode: widget.roomCode,
        seats: buildRoomBarSeats(
          battle,
          youLabel: l10n.battleYou,
          scores: scoresWhileRevealing(battle.scores, _rows, _revealedCount),
          litParticipantIds: onStage,
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.reveal.title ?? '',
                  style: context.matchText.headline.copyWith(fontSize: 17),
                ),
              ),
              Text(
                l10n.exclusiveRevealProgress(_revealedCount, _rows.length),
                style: context.matchText.caption,
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          for (final (index, row) in _rows.indexed) ...[
            ExclusiveRowTile(
              kind: row.kind,
              name: describeRowName(row, battle, l10n),
              writers: [
                if (row.kind != ExclusiveRowKind.readHit &&
                    row.kind != ExclusiveRowKind.readMiss)
                  for (final id in row.participantIds)
                    (
                      name: findNameOfParticipant(battle, id, l10n.battleYou),
                      isMe: id == battle.youParticipantId,
                    ),
              ],
              verdict: describeRowOutcome(row, battle, l10n),
              isRevealed: index < _revealedCount,
            ),
            const SizedBox(height: 6),
          ],
          Text.rich(
            TextSpan(
              text: '${l10n.exclusiveUnsaid} ',
              children: [
                TextSpan(
                  text: isDone
                      ? widget.reveal.unsaidNames.join(
                          l10n.exclusiveNameSeparator,
                        )
                      : '…',
                  style: context.matchText.caption.copyWith(
                    color: NightMatchColors.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            style: context.matchText.caption,
          ),
        ],
      ),
      answerBar: ExclusiveRevealFooter(isDone: isDone, onSkip: _showAllRows),
    );
  }
}
