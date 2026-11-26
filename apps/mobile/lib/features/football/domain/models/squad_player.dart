import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/football/domain/models/football_codes.dart';

part 'squad_player.freezed.dart';

/// A player in a match squad (the MOTM candidates later).
@freezed
abstract class SquadPlayer with _$SquadPlayer {
  const factory SquadPlayer({
    required String playerId,
    required String name,
    required String teamId,
    required SquadRole role,
    int? shirtNumber,
  }) = _SquadPlayer;
}
