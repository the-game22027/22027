import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';

/// The three lists of `round:start`. Only the captain needs them, so a message without `lists`
/// reads as no lists.
List<ExclusiveListOption> readExclusiveListOptions(JsonObjectReader data) => [
  if (data.json.containsKey('lists'))
    for (final list in data.readObjectList('lists'))
      ExclusiveListOption(
        title: list.readString('title'),
        answerCount: list.readOptionalInt('answerCount'),
      ),
];

/// `exclusive:picked`, and the same fields in a snapshot after the pick.
ExclusivePickedList readExclusivePickedList(JsonObjectReader data) =>
    ExclusivePickedList(
      list: data.readInt('list'),
      title: data.readString('title'),
      answerCount: data.readOptionalInt('answerCount'),
      isAutoPicked: data.readOptionalBool('auto') ?? false,
      slots: data.readInt('slots'),
      readSlot: data.readInt('readSlot'),
      readsPerRound: data.readInt('readsPerRound'),
      writeDeadlineAt: data.readTimestamp('writeDeadlineAt'),
    );

ExclusiveProgress readExclusiveProgress(JsonObjectReader data) =>
    ExclusiveProgress(
      filled: data.readInt('filled'),
      isLocked: data.readBool('locked'),
    );
