import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_round.dart';

SiegeCoord readSiegeCoord(JsonObjectReader coord) =>
    SiegeCoord(row: coord.readInt('row'), col: coord.readInt('col'));

List<SiegeCoord> readSiegeCoordList(List<JsonObjectReader> items) => [
  for (final item in items) readSiegeCoord(item),
];

SiegeBoard readSiegeBoard(JsonObjectReader board) => SiegeBoard(
  size: board.readInt('size'),
  cells: [
    for (final cell in board.readObjectList('cells')) _readSiegeCell(cell),
  ],
);

SiegeCell _readSiegeCell(JsonObjectReader cell) {
  final club = cell.readObject('club');
  return SiegeCell(
    club: SiegeClub(id: club.readString('id'), name: club.readString('name')),
    kind: switch (cell.readString('kind')) {
      'UCL_WINNER' => SiegeCellKind.uclWinner,
      'BALLON_DOR' => SiegeCellKind.ballonDor,
      'WORLD_CUP_WINNER' => SiegeCellKind.worldCupWinner,
      'LEAGUE_GOALS' => SiegeCellKind.leagueGoals,
      _ => SiegeCellKind.unknown,
    },
    title: cell.readString('title'),
    threshold: cell.readOptionalInt('threshold'),
  );
}

Map<String, SiegeCoord> readSiegePositions(JsonObjectReader positions) => {
  for (final id in positions.json.keys)
    id: readSiegeCoord(positions.readObject(id)),
};

Map<String, List<SiegeCoord>> readSiegePaths(JsonObjectReader paths) => {
  for (final id in paths.json.keys)
    id: readSiegeCoordList(paths.readObjectList(id)),
};

List<String?> readSiegeClosedBy(JsonObjectReader reader, String key) {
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

SiegeMissReason readSiegeMissReason(String reason) => switch (reason) {
  'WRONG' => SiegeMissReason.wrong,
  'PLAYER_ALREADY_USED' => SiegeMissReason.playerAlreadyUsed,
  'TIMEOUT' => SiegeMissReason.timeout,
  _ => SiegeMissReason.unknown,
};
