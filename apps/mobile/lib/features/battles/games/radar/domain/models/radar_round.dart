import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_card.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';

part 'radar_round.freezed.dart';

enum RadarPhase { hiding, hunting, closed }

/// What the scout showed you: one tile of your hidden player's rival, exact (`08` §22.1).
class RadarScout {
  const RadarScout({required this.axis, required this.value});

  final RadarAxis axis;
  final RadarValue value;
}

/// A `RADAR` round (`08` §22): each player hides one of their dealt cards for the other, then
/// both hunt. The readings, the guesses left and the scout are the server's; the app only keeps
/// what it sent.
@freezed
abstract class RadarRound with _$RadarRound implements CurrentRound {
  const RadarRound._();

  const factory RadarRound({
    required int roundNo,
    @Default(RadarPhase.hiding) RadarPhase phase,
    @Default(defaultRadarAxes) List<RadarAxis> axes,

    /// Your own deal.
    @Default(<RadarCard>[]) List<RadarCard> cards,
    DateTime? hideDeadlineAt,
    DateTime? huntDeadlineAt,

    /// The card you hid for the other player, once you have.
    RadarCard? hidden,

    /// Who has hidden (never which card).
    @Default(<String>{}) Set<String> hiddenBy,
    @Default(8) int maxGuesses,
    @Default(0) int scoutsLeft,
    RadarScout? scout,

    /// Every reading of the round by guesser, oldest first.
    @Default(<String, List<RadarGuess>>{})
    Map<String, List<RadarGuess>> guessesByParticipant,
  }) = _RadarRound;

  List<RadarGuess> guessesOf(String participantId) =>
      guessesByParticipant[participantId] ?? const [];

  /// A guess the server did not judge a reading (`NOT_IN_RECORDS`) spends nothing, so the count
  /// of readings is the count spent.
  int guessesLeftOf(String participantId) =>
      (maxGuesses - guessesOf(participantId).length).clamp(0, maxGuesses);
}
