import 'package:api_client/api_client.dart';

import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/home/data/mappers/matches_hub_mappers.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/domain/models/hub_week_models.dart';

/// `2026-12-09` (a local date of the week's time zone) as that day's UTC midnight.
DateTime convertLocalDate(String date) {
  final [year, month, day] = [
    for (final part in date.split('-')) int.parse(part),
  ];
  return DateTime.utc(year, month, day);
}

HubPredictionWeek convertPredictionWeek(PredictionWeekDto dto) {
  final ownPredictions = <String, HubOwnPrediction>{};
  final days = <HubWeekDay>[];
  for (final day in dto.days) {
    final matches = <HubMatch>[];
    for (final entry in day.matches) {
      final match = convertHubMatchSummary(entry.match);
      matches.add(match);
      if (entry.prediction case final prediction?) {
        if (convertHubOwnPrediction(prediction) case final own?) {
          ownPredictions[match.id] = own;
        }
      }
    }
    days.add(HubWeekDay(date: convertLocalDate(day.date), matches: matches));
  }
  return HubPredictionWeek(
    today: convertLocalDate(dto.today),
    days: days,
    ownPredictions: ownPredictions,
    serverTime: parseServerTimestamp(dto.serverTime),
    doubleMatchId: dto.doubleMatchId,
  );
}
