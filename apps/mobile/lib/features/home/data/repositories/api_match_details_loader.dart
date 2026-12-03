import 'package:api_client/api_client.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/home/data/mappers/match_details_mappers.dart';
import 'package:the_game/features/home/data/mappers/matches_hub_mappers.dart';
import 'package:the_game/features/home/data/services/matches_hub_service.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// Loads every part of the match details screen at once. The match itself must load; each extra part
/// (timeline, lineups, preview, Man of the Match) is left empty when the server does not have it yet,
/// so an older server or a missing section never blocks the screen (`09-match-details.md` §7).
class ApiMatchDetailsLoader {
  const ApiMatchDetailsLoader(this._service);

  final MatchesHubService _service;

  Future<HubMatchDetailsBundle> loadMatchDetails(
    String matchId, {
    required Future<HubOwnPrediction?> Function(String matchId)
    fetchOwnPrediction,
  }) async {
    final detail = convertHubMatchDetail(
      await _service.fetchMatchDetail(matchId),
    );
    final match = detail.match;
    final isPreKickoff =
        match.status == HubMatchStatus.scheduled && match.isPredictable;
    final results = await Future.wait<Object?>([
      fetchOwnPrediction(matchId),
      _orNull(() => _service.fetchTimeline(matchId)),
      _orNull(() => _service.fetchLineups(matchId)),
      _orNull(() => _service.fetchPreview(matchId)),
      _orNull(() => _service.fetchManOfTheMatch(matchId)),
      if (!isPreKickoff)
        _orNull(() => _service.fetchFriendsPredictions(matchId)),
    ]);
    final timeline = results[1] as MatchTimelineDto?;
    final lineups = results[2] as MatchLineupsDto?;
    final preview = results[3] as MatchPreviewDto?;
    final motm = results[4] as ManOfTheMatchDto?;
    final friends = isPreKickoff
        ? null
        : results[5] as FriendPredictionPageDto?;
    return HubMatchDetailsBundle(
      match: match,
      endedAt: detail.endedAt,
      serverTime: detail.serverTime,
      ownPrediction: results[0] as HubOwnPrediction?,
      venue: detail.venue,
      liveMinute: detail.liveMinute,
      hasLineups: detail.hasLineups,
      events: timeline == null ? const [] : convertHubMatchEvents(timeline),
      stats: timeline == null ? const [] : convertHubTeamStats(timeline),
      lineups: lineups == null ? const [] : convertHubLineups(lineups),
      preview: preview == null ? null : convertHubMatchPreview(preview),
      motm: motm == null ? null : convertHubMotmStanding(motm),
      friendsPredictions: friends == null
          ? const []
          : convertHubFriendPredictions(friends, finalScore: match.score),
    );
  }

  /// A part the server refuses (404 on an older server, 403 for friends) is simply absent.
  static Future<T?> _orNull<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiProblemError catch (error) {
      final status = error.problem.status;
      if (status == 404 || status == 403) return null;
      rethrow;
    }
  }
}
