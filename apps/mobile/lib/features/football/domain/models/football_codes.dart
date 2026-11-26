/// The open-ended codes of the football contract (API §5, "Football"). Every enum has an
/// `unknown` value for a code this app version does not know yet (API §1).
library;

enum MatchStatus {
  scheduled,
  live,
  finished,
  postponed,
  cancelled,
  abandoned,
  unknown,
}

enum TeamType { club, national, unknown }

enum SquadRole { starter, substitute, unknown }
