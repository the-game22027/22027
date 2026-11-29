import 'package:the_game/core/json/json_object_reader.dart';

/// What each `LINEUP` move is worth, as the server sent it (`pointValues`, `08` §14.6).
/// The app shows these numbers and never keeps its own copy of the scoring rules.
class LineupPointValues {
  const LineupPointValues({
    required this.correct,
    required this.captain,
    required this.accuseRight,
    required this.accuseWrong,
  });

  /// `pointValues` of `round:start`, the snapshot or the reveal.
  factory LineupPointValues.fromJson(JsonObjectReader values) =>
      LineupPointValues(
        correct: values.readInt('correct'),
        captain: values.readInt('captain'),
        accuseRight: values.readInt('accuseRight'),
        accuseWrong: values.readInt('accuseWrong'),
      );

  /// A starter placed in an ordinary slot.
  final int correct;

  /// A starter placed in the captain's slot.
  final int captain;

  /// Unmasking the fake.
  final int accuseRight;

  /// Accusing a real starter; negative (a penalty).
  final int accuseWrong;

  /// The points a placed name earned: [captain] for the captain's slot, else [correct].
  int pointsForPlacedSlot({required bool isCaptain}) =>
      isCaptain ? captain : correct;
}
