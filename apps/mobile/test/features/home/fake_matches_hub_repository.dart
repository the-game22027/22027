import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_week_models.dart';
import 'package:the_game/features/home/domain/repositories/matches_hub_repository.dart';

/// Nov 24, 2026 (Tuesday): 22=Sun (`الحد`), 23=Mon (`الإتنين`), 24=Today, 25=Wed (`الأربع`), 26=Thu.
/// Local DateTime keeps golden test wall-clock times identical across Egypt and UTC CI runners.
final sampleNowUtc = DateTime(2026, 11, 24, 19, 46);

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

  @override
  Future<int> fetchPredictionPointsTotal() async => totalPoints;

  @override
  Future<List<HubCompetition>> fetchActiveCompetitions() async => competitions;

  /// Like the server (03 §1.6): from Saturday 21 November up to tomorrow, the 25th.
  @override
  Future<HubPredictionWeek> fetchPredictionWeek() async {
    final today = DateTime.utc(2026, 11, 24);
    final days = [
      for (var offset = -3; offset <= 1; offset++)
        HubWeekDay(
          date: today.add(Duration(days: offset)),
          matches: [...?matchesByDay[today.day + offset]],
        ),
    ];
    return HubPredictionWeek(
      today: today,
      days: days,
      ownPredictions: {
        for (final day in days)
          for (final match in day.matches) match.id: ?ownPredictions[match.id],
      },
      serverTime: sampleNowUtc.toUtc(),
    );
  }

  @override
  Future<HubOwnPrediction?> fetchOwnPrediction(String matchId) async =>
      ownPredictions[matchId];

  @override
  Future<HubOwnPrediction> submitExactScorePrediction({
    required String matchId,
    required int homeGoals,
    required int awayGoals,
    String? motmPlayerId,
    bool? isDouble,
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
      motmPlayerId: motmPlayerId ?? ownPredictions[matchId]?.motmPlayerId,
      isDouble: isDouble ?? ownPredictions[matchId]?.isDouble ?? false,
    );
    ownPredictions[matchId] = saved;
    return saved;
  }

  @override
  Future<HubMatchDetailsBundle> fetchMatchDetails(String matchId) async =>
      detailsBundle!;
}
