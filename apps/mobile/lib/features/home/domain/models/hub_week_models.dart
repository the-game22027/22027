import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';

part 'hub_week_models.freezed.dart';

/// One day of the prediction week: its local date (as a UTC midnight) and its offered matches.
@freezed
abstract class HubWeekDay with _$HubWeekDay {
  const factory HubWeekDay({
    required DateTime date,
    required List<HubMatch> matches,
  }) = _HubWeekDay;
}

/// The matches tab (03 §1.6): this week from Saturday up to tomorrow, offered matches only, with
/// my prediction for each. The server decides the days; the app only shows them.
@freezed
abstract class HubPredictionWeek with _$HubPredictionWeek {
  const HubPredictionWeek._();

  const factory HubPredictionWeek({
    /// Today in the week's time zone, as a UTC midnight.
    required DateTime today,
    required List<HubWeekDay> days,
    required Map<String, HubOwnPrediction> ownPredictions,
    required DateTime serverTime,
    String? doubleMatchId,
  }) = _HubPredictionWeek;

  /// Each day's distance from today: negative for the days already played, 1 for tomorrow.
  int offsetOf(HubWeekDay day) => day.date.difference(today).inDays;

  HubWeekDay? dayAtOffset(int offset) {
    for (final day in days) {
      if (offsetOf(day) == offset) return day;
    }
    return null;
  }
}
