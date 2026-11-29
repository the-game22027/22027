import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/lineup/domain/events/lineup_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_point_values.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_feed_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// How long a `LINEUP` round and a lockout last, from the segment's public config, for the timer bar's length.
/// Null when the config does not say, or when the lockout ladder has several steps (the bar then starts full).
class LineupTimerLengths {
  const LineupTimerLengths({this.roundTime, this.lockoutTime});

  factory LineupTimerLengths.fromPublicConfig(Map<String, Object?> config) {
    final roundMs = config['roundMs'];
    final ladder = config['lockoutMs'];
    final steps = ladder is List ? ladder.whereType<num>().toSet() : <num>{};
    return LineupTimerLengths(
      roundTime: roundMs is num
          ? Duration(milliseconds: roundMs.toInt())
          : null,
      lockoutTime: steps.length == 1
          ? Duration(milliseconds: steps.single.toInt())
          : null,
    );
  }

  final Duration? roundTime;
  final Duration? lockoutTime;
}

/// Derives the default feed message from the current [round] when no live event is newer.
LineupFeedEntry describeRoundStateFeed({
  required LineupRound round,
  required String youId,
  required String rivalName,
  required bool isLockedOut,
  required AppLocalizations l10n,
}) {
  final pointValues = round.pointValues;
  if (isLockedOut) {
    return LineupFeedEntry(
      text: l10n.lineupFeedWrongByMe,
      tone: LineupFeedTone.wrong,
    );
  }
  if (round.fake != null) {
    final mine = round.fakeUnmaskedBy == youId;
    return LineupFeedEntry(
      text: mine
          ? l10n.lineupFeedUnmaskedByMe(
              round.fake!.name,
              pointValues.accuseRight,
            )
          : l10n.lineupFeedUnmaskedByRival(
              rivalName,
              round.fake!.name,
              pointValues.accuseRight,
            ),
      tone: mine ? LineupFeedTone.win : LineupFeedTone.rival,
    );
  }
  if (round.letters.isNotEmpty) {
    return LineupFeedEntry(
      text: l10n.lineupFeedHintsOut,
      tone: LineupFeedTone.hint,
    );
  }
  for (final slot in round.slots.reversed) {
    if (slot.placed != null && slot.placedBy != null) {
      final mine = slot.placedBy == youId;
      final pts = pointValues.pointsForPlacedSlot(
        isCaptain: slot.spec.isCaptain,
      );
      final name = slot.placed!.name;
      return LineupFeedEntry(
        text: slot.spec.isCaptain
            ? (mine
                  ? l10n.lineupFeedPlacedCaptainByMe(name, pts)
                  : l10n.lineupFeedPlacedCaptainByRival(rivalName, name, pts))
            : (mine
                  ? l10n.lineupFeedPlacedByMe(name, pts)
                  : l10n.lineupFeedPlacedByRival(rivalName, name, pts)),
        tone: mine ? LineupFeedTone.me : LineupFeedTone.rival,
      );
    }
  }
  return LineupFeedEntry(
    text: l10n.lineupFeedOpening,
    tone: LineupFeedTone.muted,
  );
}

/// Turns a live `LineupEvent` into a feed message when applicable (`lineup:wrong`, `lineup:accused`).
LineupFeedEntry? describeLineupEventFeed({
  required LineupEvent event,
  required String youId,
  required String rivalName,
  required LineupPointValues pointValues,
  required AppLocalizations l10n,
}) => switch (event) {
  LineupWrongName(:final participantId, :final player) => LineupFeedEntry(
    text: participantId == youId
        ? l10n.lineupFeedWrongByMe
        : player != null
        ? l10n.lineupFeedWrongByRival(rivalName, player.name)
        : l10n.lineupFeedWrongUnnamedByRival(rivalName),
    tone: participantId == youId ? LineupFeedTone.wrong : LineupFeedTone.rival,
  ),
  LineupAccused(:final participantId, isRight: false) => LineupFeedEntry(
    text: participantId == youId
        ? l10n.lineupFeedAccusedWrongByMe(-pointValues.accuseWrong)
        : l10n.lineupFeedAccusedWrongByRival(
            rivalName,
            -pointValues.accuseWrong,
          ),
    tone: participantId == youId ? LineupFeedTone.wrong : LineupFeedTone.rival,
  ),
  _ => null,
};

/// Turns a rejected `lineup:answer` command into a short status feedback.
LineupFeedEntry? describeRejectedAnswerFeed(
  BattleCommandResult result,
  AppLocalizations l10n,
) => switch (result) {
  BattleCommandRejected(code: 'LOCKED_OUT') => LineupFeedEntry(
    text: l10n.lineupFeedLockedOut,
    tone: LineupFeedTone.wrong,
  ),
  BattleCommandRejected(code: 'ALREADY_TAKEN') => LineupFeedEntry(
    text: l10n.lineupFeedAlreadyTaken,
    tone: LineupFeedTone.muted,
  ),
  BattleCommandRejected(code: 'ACCUSATION_USED') => LineupFeedEntry(
    text: l10n.lineupAccusationUsed,
    tone: LineupFeedTone.muted,
  ),
  BattleCommandRejected(code: 'ALREADY_TRIED') => LineupFeedEntry(
    text: l10n.lineupFeedAlreadyTried,
    tone: LineupFeedTone.muted,
  ),
  _ => null,
};
