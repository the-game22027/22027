import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';

/// `round:result.reveal` of an `EXCLUSIVE` round, rows in the order they are played. A row
/// whose entity has no name (a wrong entry when wrong answers are hidden) keeps a null name.
ExclusiveReveal readExclusiveReveal(Map<String, Object?> json) {
  final reveal = JsonObjectReader(json, 'round:result.reveal');
  return ExclusiveReveal(
    list: reveal.readOptionalInt('list'),
    title: reveal.readOptionalString('title'),
    rows: [for (final row in reveal.readObjectList('rows')) _readRow(row)],
    unsaidNames: [
      if (reveal.json.containsKey('unsaid'))
        for (final name in reveal.readObjectList('unsaid'))
          name.readString('name'),
    ],
    nextRoundAt: reveal.readOptionalTimestamp('nextRoundAt'),
  );
}

ExclusiveRevealRow _readRow(JsonObjectReader row) {
  final points = row.readObject('points');
  return ExclusiveRevealRow(
    kind: switch (row.readString('kind')) {
      'EXCLUSIVE' => ExclusiveRowKind.exclusive,
      'CLASH' => ExclusiveRowKind.clash,
      'BURNED' => ExclusiveRowKind.burned,
      'WRONG' => ExclusiveRowKind.wrong,
      'READ_HIT' => ExclusiveRowKind.readHit,
      'READ_MISS' => ExclusiveRowKind.readMiss,
      _ => ExclusiveRowKind.unknown,
    },
    entityName: row.readOptionalObject('entity')?.readOptionalString('name'),
    participantIds: row.readStringList('participantIds'),
    targetId: row.readOptionalString('targetId'),
    pointsByParticipant: {
      for (final participantId in points.json.keys)
        participantId: points.readInt(participantId),
    },
  );
}
