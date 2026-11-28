import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/lineup/domain/events/lineup_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_feed_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Scoring rules of a `LINEUP` segment, read from `publicConfig['points']` (`08 §14.6`).
class LineupScoringConfig {
  const LineupScoringConfig({
    this.correct = 1,
    this.captain = 2,
    this.accuseRight = 3,
    this.accuseWrongPenalty = 2,
    this.roundMs = 60000,
    this.lockoutMs = 2000,
  });

  factory LineupScoringConfig.fromPublicConfig(Map<String, Object?> config) {
    final points = config['points'];
    final map = points is Map<Object?, Object?>
        ? points
        : const <Object?, Object?>{};
    int readInt(Object? raw, int fallback) =>
        raw is num ? raw.toInt() : fallback;
    final lockouts = config['lockoutMs'];
    final firstLockout = lockouts is List && lockouts.isNotEmpty
        ? readInt(lockouts.first, 2000)
        : 2000;
    return LineupScoringConfig(
      correct: readInt(map['correct'], 1),
      captain: readInt(map['captain'], 2),
      accuseRight: readInt(map['accuseRight'], 3),
      accuseWrongPenalty: readInt(map['accuseWrong'], -2).abs(),
      roundMs: readInt(config['roundMs'], 60000),
      lockoutMs: firstLockout,
    );
  }

  final int correct;
  final int captain;
  final int accuseRight;
  final int accuseWrongPenalty;
  final int roundMs;
  final int lockoutMs;
}

/// Computes live round points for [participantId] from placed slots and unmasked fake.
int computeLiveRoundPoints({
  required LineupRound round,
  required String participantId,
  required LineupScoringConfig scoring,
  required int wrongAccusationsCount,
}) {
  var total = 0;
  for (final slot in round.slots) {
    if (slot.placedBy == participantId) {
      total += slot.spec.isCaptain ? scoring.captain : scoring.correct;
    }
  }
  if (round.fakeUnmaskedBy == participantId) total += scoring.accuseRight;
  total -= wrongAccusationsCount * scoring.accuseWrongPenalty;
  return total;
}

/// Derives the default feed message from the current [round] when no live event is newer.
LineupFeedEntry describeRoundStateFeed({
  required LineupRound round,
  required String youId,
  required String rivalName,
  required bool isLockedOut,
  required LineupScoringConfig scoring,
  required AppLocalizations l10n,
}) {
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
          ? l10n.lineupFeedUnmaskedByMe(round.fake!.name, scoring.accuseRight)
          : l10n.lineupFeedUnmaskedByRival(
              rivalName,
              round.fake!.name,
              scoring.accuseRight,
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
      final pts = slot.spec.isCaptain ? scoring.captain : scoring.correct;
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
  required LineupScoringConfig scoring,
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
        ? l10n.lineupFeedAccusedWrongByMe(scoring.accuseWrongPenalty)
        : l10n.lineupFeedAccusedWrongByRival(
            rivalName,
            scoring.accuseWrongPenalty,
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
