import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_world.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_status_strip.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Whose move it is on the board and what the clocks say, read once per tick from the round.
class HexLiveStatus {
  const HexLiveStatus._({
    required this.round,
    required this.youId,
    required this.isClearMode,
    required this.isMyPick,
    required this.isRivalPick,
    required this.isRacing,
    required this.secondsLeft,
    required this.myLockSeconds,
  });

  factory HexLiveStatus.of(
    HexRound round,
    String youId,
    bool isClearMode,
    DateTime serverNow,
  ) {
    final myLock = round.lockedUntil[youId];
    return HexLiveStatus.fromSeconds(
      round,
      youId,
      isClearMode,
      secondsLeft: countSecondsLeft(round.deadline, serverNow),
      myLockSeconds: myLock == null ? 0 : countSecondsLeft(myLock, serverNow),
    );
  }

  factory HexLiveStatus.fromSeconds(
    HexRound round,
    String youId,
    bool isClearMode, {
    required int secondsLeft,
    required int myLockSeconds,
  }) {
    final isPicking = round.phase == HexPhase.picking;
    return HexLiveStatus._(
      round: round,
      youId: youId,
      isClearMode: isClearMode,
      isMyPick: isPicking && round.turnParticipantId == youId,
      isRivalPick: isPicking && round.turnParticipantId != youId,
      isRacing: round.phase == HexPhase.racing && round.racingCell != null,
      secondsLeft: secondsLeft,
      myLockSeconds: myLockSeconds,
    );
  }

  final HexRound round;
  final String youId;
  final bool isClearMode;
  final bool isMyPick;
  final bool isRivalPick;

  /// A cell is being raced; after a claim the server goes straight to the next turn.
  final bool isRacing;
  final int secondsLeft;
  final int myLockSeconds;

  bool get isWestEast => round.sides[youId] != HexSide.northSouth;

  HexFieldMode get worldMode {
    if (isMyPick) return isClearMode ? HexFieldMode.clear : HexFieldMode.myPick;
    if (isRivalPick) return HexFieldMode.rivalPick;
    if (isRacing) {
      return myLockSeconds > 0
          ? HexFieldMode.locked
          : round.wasRaceCleared
          ? HexFieldMode.clear
          : HexFieldMode.race;
    }
    final winner = round.lastRace?.winnerId;
    return winner == null
        ? HexFieldMode.calm
        : winner == youId
        ? HexFieldMode.claimedMe
        : HexFieldMode.claimedRival;
  }

  /// [pickSeconds] is the length of a pick (`pickMs`), as the strip names it.
  HexStatusStrip buildStrip(
    BuildContext context,
    String rivalName,
    int pickSeconds,
  ) {
    final l10n = AppLocalizations.of(context);
    final isLocked = isRacing && myLockSeconds > 0;
    final (chip, chipColor, chipText) = isMyPick
        ? (
            isClearMode ? l10n.hexChipClear : l10n.hexChipMyPick,
            NightMatchColors.accent,
            NightMatchColors.onAccent,
          )
        : isRivalPick
        ? (
            l10n.hexChipRivalPick(rivalName),
            NightMatchColors.rival,
            NightMatchColors.pitchNight,
          )
        : isLocked
        ? (l10n.hexChipLocked, NightMatchColors.wrong, NightMatchColors.ink)
        : (
            l10n.hexChipRace,
            NightMatchColors.accent,
            NightMatchColors.onAccent,
          );
    final middle = isMyPick
        ? (isClearMode
              ? l10n.hexStatusClear(rivalName)
              : l10n.hexStatusMyPick(pickSeconds))
        : isRivalPick
        ? l10n.hexStatusRivalPick(rivalName)
        : l10n.hexStatusRace(
            round.turnParticipantId == youId ? l10n.hexYou : rivalName,
          );
    return HexStatusStrip(
      chip: chip,
      chipColor: chipColor,
      chipTextColor: chipText,
      middle: middle,
      secondsLeft: secondsLeft,
      isClockUrgent:
          (isMyPick && secondsLeft <= 2) || (isRacing && secondsLeft <= 4),
    );
  }
}
