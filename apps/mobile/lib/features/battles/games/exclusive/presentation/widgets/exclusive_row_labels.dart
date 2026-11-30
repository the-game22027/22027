import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_seats.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The points of a row as one signed number: yours when you are in the row, else the first
/// player's. The server sends them; this only picks which one to show.
int pickPointsToShow(ExclusiveRevealRow row, String youParticipantId) =>
    row.pointsByParticipant[youParticipantId] ??
    row.pointsByParticipant.values.firstOrNull ??
    0;

String formatSignedPoints(int points) => points > 0 ? '+$points' : '$points';

/// The big text of a row: the name, or for a read who read whom and what.
String describeRowName(
  ExclusiveRevealRow row,
  BattleState battle,
  AppLocalizations l10n,
) {
  final name = row.entityName ?? l10n.exclusiveHiddenName;
  if (row.kind != ExclusiveRowKind.readHit &&
      row.kind != ExclusiveRowKind.readMiss) {
    return name;
  }
  final readerId = row.participantIds.firstOrNull ?? '';
  final target = findNameOfParticipant(
    battle,
    row.targetId ?? '',
    l10n.battleYou,
  );
  return readerId == battle.youParticipantId
      ? l10n.exclusiveReadRowYou(target, name)
      : l10n.exclusiveReadRowOther(
          findNameOfParticipant(battle, readerId, l10n.battleYou),
          target,
          name,
        );
}

/// The verdict at the end of a row: «انفرادة +2», «تصادم», «اتحرقت»…
String describeRowOutcome(
  ExclusiveRevealRow row,
  BattleState battle,
  AppLocalizations l10n,
) {
  final points = formatSignedPoints(
    pickPointsToShow(row, battle.youParticipantId),
  );
  return switch (row.kind) {
    ExclusiveRowKind.exclusive => l10n.exclusiveOutExclusive(points),
    ExclusiveRowKind.clash => l10n.exclusiveOutClash,
    ExclusiveRowKind.burned => l10n.exclusiveOutBurned,
    ExclusiveRowKind.wrong => l10n.exclusiveOutWrong(points),
    ExclusiveRowKind.readHit => l10n.exclusiveOutReadHit(points),
    ExclusiveRowKind.readMiss => l10n.exclusiveOutReadMiss(points),
    ExclusiveRowKind.unknown => '',
  };
}
