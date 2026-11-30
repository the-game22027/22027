import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_config.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_list_card.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_panel.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_seats.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/stage_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The captain picks one of three lists (artboard `ExclusivePick`). Everyone else waits and sees
/// the same lists. The server picks at random when the time runs out.
class ExclusivePickView extends StatefulWidget {
  const ExclusivePickView({
    required this.battle,
    required this.round,
    required this.onPickList,
    this.roomCode,
    this.initialSelectedList,
    super.key,
  });

  final BattleState battle;
  final ExclusiveRound round;
  final String? roomCode;

  /// Sends the pick; the server answers with `exclusive:picked`.
  final Future<void> Function(int list) onPickList;

  /// For golden tests: the list shown as selected.
  final int? initialSelectedList;

  @override
  State<ExclusivePickView> createState() => _ExclusivePickViewState();
}

class _ExclusivePickViewState extends State<ExclusivePickView> {
  late int? _selectedList = widget.initialSelectedList;
  bool _isSending = false;

  bool get _isCaptain =>
      widget.round.captainId == widget.battle.youParticipantId;

  Future<void> _confirm() async {
    final list = _selectedList;
    if (list == null || _isSending) return;
    setState(() => _isSending = true);
    await widget.onPickList(list);
    if (mounted) setState(() => _isSending = false);
  }

  String? _findNextCaptainName(String youLabel) {
    final round = widget.round;
    final roundCount = readExclusiveCount(
      widget.battle.publicConfig,
      'roundCount',
    );
    if (round.order.isEmpty ||
        (roundCount != null && round.roundNo >= roundCount)) {
      return null;
    }
    final nextId = round.order[round.roundNo % round.order.length];
    return findNameOfParticipant(widget.battle, nextId, youLabel);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = widget.round;
    final captainName = findNameOfParticipant(
      widget.battle,
      round.captainId,
      l10n.battleYou,
    );
    final nextCaptain = _findNextCaptainName(l10n.battleYou);
    return BattleScaffold(
      world: const StageWorld(
        mode: StageMode.pick,
        presence: WorldPresence.faint,
      ),
      bar: RoomBar(
        gameName: l10n.playExclusiveName,
        roundLabel: describeExclusiveRound(widget.battle, round.roundNo, l10n),
        roomCode: widget.roomCode,
        seats: buildRoomBarSeats(widget.battle, youLabel: l10n.battleYou),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.large,
          MatchSpacing.large,
          MatchSpacing.large,
          MatchSpacing.large,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _isCaptain
                      ? l10n.exclusiveCaptainYou
                      : l10n.exclusiveCaptainOther(captainName),
                  style: context.matchText.headline.copyWith(
                    fontSize: 24,
                    color: NightMatchColors.amber,
                  ),
                ),
              ),
              if (nextCaptain != null)
                Pill(label: l10n.exclusiveNextCaptain(nextCaptain)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _isCaptain
                ? l10n.exclusivePickHint
                : l10n.exclusivePickWaitHint(captainName),
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          for (final (index, list) in round.lists.indexed) ...[
            ExclusiveListCard(
              title: list.title,
              answerCount: list.answerCount,
              isSelected: _selectedList == index,
              onTap: _isCaptain && !_isSending
                  ? () => setState(() => _selectedList = index)
                  : null,
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
      answerBar: ExclusivePanel(
        prompt: _isCaptain
            ? l10n.exclusivePickPrompt
            : l10n.exclusivePickWaitPrompt,
        deadline: round.pickDeadlineAt,
        totalTime: readExclusiveDuration(widget.battle.publicConfig, 'pickMs'),
        children: [
          if (_isCaptain)
            AmberButton(
              label: l10n.exclusivePickConfirm,
              isBusy: _isSending,
              onPressed: _selectedList == null ? null : _confirm,
            ),
        ],
      ),
    );
  }
}
