import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';

/// Nov 24, 2026 (Tuesday): 22=Sun (`الحد`), 23=Mon (`الإتنين`), 24=Today, 25=Wed (`الأربع`), 26=Thu.
final sampleNowUtc = DateTime.utc(2026, 11, 24, 19, 46);

class FakeMatchesHubRepository implements MatchesHubRepository {
  FakeMatchesHubRepository({
    required this.competitions,
    required this.matchesByDay,
    required this.ownPredictions,
    this.detailsBundle,
    this.totalPoints = 124,
  });

  final List<HubCompetition> competitions;
  final Map<int, List<HubMatch>> matchesByDay;
  final Map<String, HubOwnPrediction> ownPredictions;
  final int totalPoints;
  HubMatchDetailsBundle? detailsBundle;
  final List<({String matchId, int home, int away})> submittedPredictions = [];
  final List<({String matchId, String playerId})> submittedMotmVotes = [];

  @override
  Future<int> fetchPredictionPointsTotal() async => totalPoints;

  @override
  Future<List<HubCompetition>> fetchActiveCompetitions() async => competitions;

  @override
  Future<List<HubMatch>> fetchMatchesForRange({
    required DateTime fromUtc,
    required DateTime toUtc,
    String? competitionId,
  }) async {
    // Every day of the range [fromUtc, toUtc), like the server.
    final matches = [
      for (
        var day = fromUtc;
        day.isBefore(toUtc);
        day = day.add(const Duration(days: 1))
      )
        ...?matchesByDay[day.day],
    ];
    if (competitionId == null) return matches;
    return [
      for (final match in matches)
        if (match.competitionId == competitionId) match,
    ];
  }

  @override
  Future<HubOwnPrediction?> fetchOwnPrediction(String matchId) async =>
      ownPredictions[matchId];

  @override
  Future<HubOwnPrediction> submitExactScorePrediction({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
  }) async {
    submittedPredictions.add((
      matchId: matchId,
      home: homeGoals,
      away: awayGoals,
    ));
    final saved = HubOwnPrediction(
      homeGoals: homeGoals,
      awayGoals: awayGoals,
      isLocked: false,
    );
    ownPredictions[matchId] = saved;
    return saved;
  }

  @override
  Future<HubMatchDetailsBundle> fetchMatchDetails(String matchId) async =>
      detailsBundle!;

  @override
  Future<MotmPoll?> submitMotmVote({
    required String matchId,
    required String playerId,
  }) async {
    submittedMotmVotes.add((matchId: matchId, playerId: playerId));
    final poll = detailsBundle?.motmPoll?.copyWith(selectedPlayerId: playerId);
    if (detailsBundle != null && poll != null) {
      detailsBundle = detailsBundle!.copyWith(motmPoll: poll);
    }
    return poll;
  }
}
