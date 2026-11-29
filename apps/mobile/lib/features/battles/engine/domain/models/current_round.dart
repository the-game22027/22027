/// The round being played, as one game's module shapes it (ADR-0028). The engine only knows
/// its number; every game extends it with its own state.
abstract class CurrentRound {
  const CurrentRound(this.roundNo);

  final int roundNo;
}
