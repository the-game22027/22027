import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_reveal.dart';

/// Reads the `round:result` reveal of a `SIEGE` round, or null for another game's reveal.
SiegeReveal? tryReadSiegeReveal(RoundEnded ended) {
  final raw = ended.reveal;
  if (!raw.containsKey('paths') || !raw.containsKey('board')) return null;
  final reveal = JsonObjectReader(raw, 'siege reveal');
  final board = reveal.readObject('board');
  final pathsObj = reveal.readObject('paths');
  final answersObj = reveal.readOptionalObject('answers');
  return SiegeReveal(
    roundNo: ended.roundNo,
    outcome: switch (reveal.readString('outcome')) {
      'TRAPPED' => SiegeOutcome.trapped,
      'MAX_TURNS' => SiegeOutcome.maxTurns,
      'FORFEIT' => SiegeOutcome.forfeit,
      _ => SiegeOutcome.unknown,
    },
    trappedId: reveal.readOptionalString('trappedId'),
    closedBy: _readClosedBy(board, 'closedBy'),
    paths: {
      for (final participantId in pathsObj.json.keys)
        participantId: [
          for (final item in pathsObj.readObjectList(participantId))
            SiegeCoord(row: item.readInt('row'), col: item.readInt('col')),
        ],
    },
    answers: answersObj == null
        ? const {}
        : {
            for (final key in answersObj.json.keys)
              if (int.tryParse(key) != null)
                int.parse(key): answersObj.readStringList(key),
          },
    winnerIds: ended.winnerParticipantIds,
    pointsByParticipant: ended.pointsByParticipant,
  );
}

List<String?> _readClosedBy(JsonObjectReader reader, String key) {
  final raw = reader.json[key];
  if (raw is! List<Object?>) {
    throw FormatException('${reader.context}: "$key" should be List, got $raw');
  }
  final result = <String?>[];
  for (final entry in raw) {
    if (entry == null || entry is String) {
      result.add(entry as String?);
    } else {
      throw FormatException(
        '${reader.context}: "$key" entry should be String?, got $entry',
      );
    }
  }
  return result;
}
