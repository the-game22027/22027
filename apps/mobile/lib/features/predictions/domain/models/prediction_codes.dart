/// Codes and failure reasons of the predictions contract (API §5, §6.4).
library;

enum MatchOutcome { home, draw, away, unknown }

enum PredictionStatus {
  active,

  /// The match was cancelled or abandoned: the prediction no longer counts.
  voided,
  unknown,
}

/// Why another player's predictions cannot be read (`GET /v1/users/{userId}/predictions`).
enum VisiblePredictionsFailureReason { userNotFound }

const visiblePredictionsFailureReasonsByCode = {
  'USER_NOT_FOUND': VisiblePredictionsFailureReason.userNotFound,
};
