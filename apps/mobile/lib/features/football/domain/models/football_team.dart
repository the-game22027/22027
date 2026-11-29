import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/football/domain/models/football_codes.dart';

part 'football_team.freezed.dart';

@freezed
abstract class FootballTeam with _$FootballTeam {
  const factory FootballTeam({
    required String id,
    required String name,
    required TeamType type,
    String? shortName,
    String? crestUrl,
  }) = _FootballTeam;
}
