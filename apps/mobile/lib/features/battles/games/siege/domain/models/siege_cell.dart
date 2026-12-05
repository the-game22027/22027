import 'package:freezed_annotation/freezed_annotation.dart';

part 'siege_cell.freezed.dart';

/// The four question kinds a `SIEGE` board cell can carry (`08` §25.4).
enum SiegeCellKind {
  uclWinner,
  ballonDor,
  worldCupWinner,
  leagueGoals,
  unknown,
}

/// Coordinates on a `SIEGE` board (`row` 0 at top, `col` 0 at left, always LTR).
@freezed
abstract class SiegeCoord with _$SiegeCoord {
  const SiegeCoord._();

  const factory SiegeCoord({required int row, required int col}) = _SiegeCoord;

  int indexIn(int size) => row * size + col;
}

/// The club shown on a `SIEGE` board cell (`club.id` is the catalog UUID).
@freezed
abstract class SiegeClub with _$SiegeClub {
  const factory SiegeClub({required String id, required String name}) =
      _SiegeClub;
}

/// One cell of a `SIEGE` board (`08` §25.5).
@freezed
abstract class SiegeCell with _$SiegeCell {
  const factory SiegeCell({
    required SiegeClub club,
    required SiegeCellKind kind,
    required String title,
    int? threshold,
  }) = _SiegeCell;
}

/// The `size × size` board sent in `round:start` and `battle:snapshot`.
@freezed
abstract class SiegeBoard with _$SiegeBoard {
  const SiegeBoard._();

  const factory SiegeBoard({
    required int size,
    required List<SiegeCell> cells,
  }) = _SiegeBoard;

  SiegeCell cellAt(SiegeCoord coord) => cells[coord.indexIn(size)];
}
