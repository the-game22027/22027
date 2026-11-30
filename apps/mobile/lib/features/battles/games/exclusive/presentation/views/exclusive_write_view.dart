import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_config.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_entry_input.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_list_header.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_lock_button.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_panel.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_read_chips.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_seats.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_secret_strip.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_slot_tile.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/stage_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Everyone writes their names in secret (artboard `ExclusiveWrite`). Your boxes show what the
/// server holds for you; the others show only who handed in (the ticks on the room bar).
class ExclusiveWriteView extends StatefulWidget {
  const ExclusiveWriteView({
    required this.battle,
    required this.round,
    required this.onWriteName,
    required this.onReadFriend,
    required this.onClearSlot,
    required this.onLock,
    this.roomCode,
    this.initialReadTargetId,
    super.key,
  });

  final BattleState battle;
  final ExclusiveRound round;
  final String? roomCode;

  /// Each returns true when the server accepted the command.
  final Future<bool> Function(int slot, String text) onWriteName;
  final Future<bool> Function(String targetId, String text) onReadFriend;
  final Future<void> Function(int slot) onClearSlot;
  final Future<void> Function() onLock;

  /// For golden tests: start in read mode on this friend.
  final String? initialReadTargetId;

  @override
  State<ExclusiveWriteView> createState() => _ExclusiveWriteViewState();
}

class _ExclusiveWriteViewState extends State<ExclusiveWriteView> {
  late String? _readTargetId = widget.initialReadTargetId;

  ExclusiveRound get _round => widget.round;
  bool get _isLocked =>
      _round.progressOf(widget.battle.youParticipantId).isLocked;
  int get _slotCount => _round.picked?.slots ?? 3;

  int? _findFirstFreeSlot() {
    for (var slot = 0; slot < _slotCount; slot++) {
      if (_round.entryInSlot(slot) == null) return slot;
    }
    return null;
  }

  Future<bool> _submit(String text) async {
    final targetId = _readTargetId;
    final isAccepted = targetId != null
        ? await widget.onReadFriend(targetId, text)
        : switch (_findFirstFreeSlot()) {
            final slot? => await widget.onWriteName(slot, text),
            null => false,
          };
    if (isAccepted && mounted) setState(() => _readTargetId = null);
    return isAccepted;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battle = widget.battle;
    final picked = _round.picked;
    final others = [
      for (final player in listPlayersWithMeFirst(battle).skip(1))
        if (!player.hasForfeited)
          ExclusiveReadTarget(
            participantId: player.participantId,
            name: player.displayName,
          ),
    ];
    final readTarget = others
        .where((target) => target.participantId == _readTargetId)
        .firstOrNull;
    final canRead =
        !_isLocked &&
        _round.readsUsed < (picked?.readsPerRound ?? 1) &&
        _findFirstFreeSlot() != null;
    final lockedNames = [
      for (final other in others)
        if (_round.progressOf(other.participantId).isLocked) other.name,
    ];
    final pickedBy = picked?.isAutoPicked ?? false
        ? l10n.exclusivePickedByServer
        : _round.captainId == battle.youParticipantId
        ? l10n.exclusivePickedByYou
        : l10n.exclusivePickedBy(
            findNameOfParticipant(battle, _round.captainId, l10n.battleYou),
          );
    return BattleScaffold(
      world: const StageWorld(presence: WorldPresence.faint),
      bar: RoomBar(
        gameName: l10n.playExclusiveName,
        roundLabel: describeExclusiveRound(battle, _round.roundNo, l10n),
        roomCode: widget.roomCode,
        seats: buildRoomBarSeats(
          battle,
          youLabel: l10n.battleYou,
          round: _round,
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
        children: [
          ExclusiveListHeader(
            pickedByLabel: pickedBy,
            title: picked?.title ?? '',
            answerCount: picked?.answerCount,
          ),
          const SizedBox(height: MatchSpacing.medium),
          ExclusiveSecretStrip(lockedNames: lockedNames),
          const SizedBox(height: MatchSpacing.small),
          for (var slot = 0; slot < _slotCount; slot++) ...[
            ExclusiveSlotTile(
              slotNo: slot + 1,
              entry: _round.entryInSlot(slot),
              readTargetName: others
                  .where(
                    (t) =>
                        t.participantId == _round.entryInSlot(slot)?.targetId,
                  )
                  .firstOrNull
                  ?.name,
              onClear: _isLocked ? null : () => widget.onClearSlot(slot),
            ),
            const SizedBox(height: MatchSpacing.small),
          ],
        ],
      ),
      answerBar: ExclusivePanel(
        prompt: readTarget == null
            ? l10n.exclusiveNamePrompt
            : l10n.exclusiveReadPrompt(readTarget.name),
        deadline: picked?.writeDeadlineAt,
        totalTime: readExclusiveDuration(battle.publicConfig, 'writeMs'),
        children: [
          ExclusiveReadChips(
            targets: others,
            selectedTargetId: _readTargetId,
            canRead: canRead,
            onSelectName: () => setState(() => _readTargetId = null),
            onSelectTarget: (id) => setState(() => _readTargetId = id),
          ),
          ExclusiveEntryInput(
            key: ValueKey(readTarget?.participantId),
            placeholder: readTarget == null
                ? l10n.exclusiveNamePlaceholder
                : l10n.exclusiveReadPlaceholder(readTarget.name),
            sendLabel: readTarget == null
                ? l10n.exclusiveNameSend
                : l10n.exclusiveReadSend,
            accent: readTarget == null
                ? NightMatchColors.amber
                : NightMatchColors.rival,
            isEnabled:
                !_isLocked &&
                (readTarget != null || _findFirstFreeSlot() != null),
            onSubmitted: _submit,
          ),
          ExclusiveLockButton(
            label: _isLocked ? l10n.exclusiveLocked : l10n.exclusiveLockButton,
            onPressed: _isLocked ? null : widget.onLock,
          ),
        ],
      ),
    );
  }
}
