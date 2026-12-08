import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_state.dart';

HubMatch _match({
  required String id,
  required String competitionId,
  required String competitionName,
  required DateTime kickoffAt,
  HubMatchStatus status = HubMatchStatus.scheduled,
  String? roundLabel,
}) => HubMatch(
  id: id,
  competitionId: competitionId,
  competitionName: competitionName,
  roundLabel: roundLabel,
  homeTeam: const HubTeam(id: 'h', name: 'Home', shortName: 'HOM'),
  awayTeam: const HubTeam(id: 'a', name: 'Away', shortName: 'AWY'),
  kickoffAt: kickoffAt,
  status: status,
  isPredictable: status == HubMatchStatus.scheduled,
);

void main() {
  final competitions = [
    const HubCompetition(id: 'c-pl', name: 'Premier League', code: 'EPL'),
    const HubCompetition(id: 'c-ucl', name: 'Champions League', code: 'UCL'),
    const HubCompetition(id: 'c-eg', name: 'Egyptian League', code: 'EGY'),
  ];

  test(
    'groups matches by competition, puts live leagues first, and sorts within each league',
    () {
      final state = MatchesHubState(
        selectedDayOffset: 0,
        totalPoints: 0,
        competitions: competitions,
        ownPredictions: const {},
        serverTime: DateTime.utc(2026, 11, 24),
        dayMatches: [
          _match(
            id: 'pl-late',
            competitionId: 'c-pl',
            competitionName: 'Premier League',
            kickoffAt: DateTime.utc(2026, 11, 24, 21, 0),
            roundLabel: 'GW 12',
          ),
          _match(
            id: 'eg-only',
            competitionId: 'c-eg',
            competitionName: 'Egyptian League',
            kickoffAt: DateTime.utc(2026, 11, 24, 18, 0),
            roundLabel: 'Round 8',
          ),
          _match(
            id: 'ucl-fin',
            competitionId: 'c-ucl',
            competitionName: 'Champions League',
            kickoffAt: DateTime.utc(2026, 11, 24, 19, 45),
            status: HubMatchStatus.finished,
            roundLabel: 'MD 5',
          ),
          _match(
            id: 'ucl-live',
            competitionId: 'c-ucl',
            competitionName: 'Champions League',
            kickoffAt: DateTime.utc(2026, 11, 24, 19, 45),
            status: HubMatchStatus.live,
            roundLabel: 'MD 5',
          ),
          _match(
            id: 'pl-early',
            competitionId: 'c-pl',
            competitionName: 'Premier League',
            kickoffAt: DateTime.utc(2026, 11, 24, 19, 0),
            roundLabel: 'GW 12',
          ),
        ],
      );

      final groups = state.competitionGroupsFor(const {});

      expect(groups.map((g) => g.competitionId), ['c-ucl', 'c-pl', 'c-eg']);
      expect(groups[0].competitionCode, 'UCL');
      expect(groups[0].hasLiveMatch, isTrue);
      expect(groups[0].roundLabel, 'MD 5');
      expect(groups[0].matches.map((m) => m.id), ['ucl-live', 'ucl-fin']);
      expect(groups[1].matches.map((m) => m.id), ['pl-early', 'pl-late']);
      expect(groups[2].matches.map((m) => m.id), ['eg-only']);
    },
  );

  test(
    'filters by chosen competition ids and drops mixed round labels cleanly',
    () {
      final state = MatchesHubState(
        selectedDayOffset: 0,
        totalPoints: 0,
        competitions: competitions,
        ownPredictions: const {},
        serverTime: DateTime.utc(2026, 11, 24),
        dayMatches: [
          _match(
            id: 'pl-1',
            competitionId: 'c-pl',
            competitionName: 'Premier League',
            kickoffAt: DateTime.utc(2026, 11, 24, 19, 0),
            roundLabel: 'GW 12',
          ),
          _match(
            id: 'pl-2',
            competitionId: 'c-pl',
            competitionName: 'Premier League',
            kickoffAt: DateTime.utc(2026, 11, 24, 21, 0),
            roundLabel: 'GW 13',
          ),
          _match(
            id: 'eg-1',
            competitionId: 'c-eg',
            competitionName: 'Egyptian League',
            kickoffAt: DateTime.utc(2026, 11, 24, 20, 0),
          ),
        ],
      );

      final groups = state.competitionGroupsFor({'c-pl'});

      expect(groups, hasLength(1));
      expect(groups.single.competitionId, 'c-pl');
      expect(groups.single.roundLabel, isNull);
    },
  );
}
