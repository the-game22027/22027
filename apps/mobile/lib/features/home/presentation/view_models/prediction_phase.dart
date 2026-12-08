import 'package:the_game/features/home/domain/models/hub_match_models.dart';

/// Where a match stands for predicting, read from what the server sent: its status, whether it is
/// still predictable, and its kickoff (03 §1.1). The server still decides on every save.
enum PredictionPhase {
  /// Before kickoff: the pick can be made or changed.
  open,

  /// Kickoff has passed but no live or final update has arrived yet: the pick is locked.
  locked,
  live,
  finished,

  /// The pick is kept for the new date (DEC-24).
  postponed,

  /// Cancelled or abandoned: the pick will not count.
  calledOff,
}

/// [nowUtc] only closes a match whose kickoff passes while the screen is open.
PredictionPhase findPredictionPhase(HubMatch match, DateTime nowUtc) =>
    switch (match.status) {
      HubMatchStatus.live => PredictionPhase.live,
      HubMatchStatus.finished => PredictionPhase.finished,
      HubMatchStatus.postponed => PredictionPhase.postponed,
      HubMatchStatus.cancelled ||
      HubMatchStatus.abandoned => PredictionPhase.calledOff,
      HubMatchStatus.scheduled
          when match.isPredictable && match.kickoffAt.isAfter(nowUtc) =>
        PredictionPhase.open,
      HubMatchStatus.scheduled ||
      HubMatchStatus.unknown => PredictionPhase.locked,
    };
