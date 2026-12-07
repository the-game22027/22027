import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/game_setup_view_model.dart';
import 'package:the_game/features/football/presentation/view_models/football_queries.dart';
import 'package:the_game/features/football/presentation/view_models/match_list_view_model.dart';
import 'package:the_game/features/home/presentation/view_models/match_details_view_model.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';
import 'package:the_game/features/home/presentation/view_models/matches_week_overview.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_queries.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_view_model.dart';

/// Refreshes every server-localized query when the player switches app language, so competition
/// names, team names, round labels, leaderboards and battle topics follow immediately.
final languageDataSyncProvider = Provider<void>((ref) {
  ref.listen(appLanguageControllerProvider, (previous, next) {
    if (previous == null || previous == next) return;
    ref
      ..invalidate(predictionWeekProvider)
      ..invalidate(matchesHubViewModelProvider)
      ..invalidate(matchDetailsViewModelProvider)
      ..invalidate(activeCompetitionsProvider)
      ..invalidate(matchDetailProvider)
      ..invalidate(matchSquadsProvider)
      ..invalidate(matchListProvider)
      ..invalidate(leaderboardPeriodsProvider)
      ..invalidate(leaderboardFirstPageProvider)
      ..invalidate(myRankProvider)
      ..invalidate(leaderboardBoardProvider)
      ..invalidate(gameSetupViewModelProvider);
  });
});
