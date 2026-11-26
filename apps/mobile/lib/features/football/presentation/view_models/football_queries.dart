/// Read-only football data for screens, one provider per query.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/football/domain/models/competition.dart';
import 'package:the_game/features/football/domain/models/match_detail.dart';
import 'package:the_game/features/football/domain/models/squad_player.dart';
import 'package:the_game/features/football/football_providers.dart';

final activeCompetitionsProvider =
    FutureProvider.autoDispose<List<Competition>>(
      (ref) => ref.watch(footballRepositoryProvider).fetchActiveCompetitions(),
    );

final matchDetailProvider = FutureProvider.autoDispose
    .family<MatchDetail, String>(
      (ref, matchId) =>
          ref.watch(footballRepositoryProvider).fetchMatchDetail(matchId),
    );

final matchSquadsProvider = FutureProvider.autoDispose
    .family<List<SquadPlayer>, String>(
      (ref, matchId) =>
          ref.watch(footballRepositoryProvider).fetchMatchSquads(matchId),
    );
