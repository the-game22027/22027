import 'package:the_game/core/json/json_object_reader.dart';

/// One of the three lists the captain picks from (`round:start`, `08` §23.1). [answerCount] is
/// shown only when the server sends it (`showAnswerCount`, DEC-94 c).
class ExclusiveListOption {
  const ExclusiveListOption({required this.title, this.answerCount});

  final String title;
  final int? answerCount;
}

/// The list the round is played on (`exclusive:picked`): [slots] boxes to fill, the last one
/// ([readSlot]) may hold a «قريتك» read instead of a name, [readsPerRound] times at most.
class ExclusivePickedList {
  const ExclusivePickedList({
    required this.list,
    required this.title,
    required this.slots,
    required this.readSlot,
    required this.readsPerRound,
    required this.writeDeadlineAt,
    this.answerCount,
    this.isAutoPicked = false,
  });

  /// 0..2, the index among the three lists.
  final int list;
  final String title;
  final int? answerCount;

  /// True when the server picked the list because the captain ran out of time.
  final bool isAutoPicked;
  final int slots;
  final int readSlot;
  final int readsPerRound;
  final DateTime writeDeadlineAt;
}

enum ExclusiveEntryKind { name, read }

/// One of your own slots, as you typed it. Nobody else's are ever sent before the reveal
/// (`08` §23.2). A read has the [targetId] of the friend you guess.
class ExclusiveEntry {
  const ExclusiveEntry({
    required this.slot,
    required this.kind,
    required this.text,
    this.targetId,
  });

  final int slot;
  final ExclusiveEntryKind kind;
  final String text;
  final String? targetId;
}

/// What the others may know of a player while writing: how many slots are filled and whether
/// they handed in (`exclusive:progress`), never what is written.
class ExclusiveProgress {
  const ExclusiveProgress({required this.filled, required this.isLocked});

  static const nothingYet = ExclusiveProgress(filled: 0, isLocked: false);

  final int filled;
  final bool isLocked;
}

/// Your own slots as typed: the `data.entries` of a write, clear, read ack and of a snapshot.
List<ExclusiveEntry> readExclusiveEntries(List<JsonObjectReader> entries) => [
  for (final entry in entries)
    ExclusiveEntry(
      slot: entry.readInt('slot'),
      kind: entry.readString('kind') == 'READ'
          ? ExclusiveEntryKind.read
          : ExclusiveEntryKind.name,
      text: entry.readString('text'),
      targetId: entry.readOptionalString('targetId'),
    ),
];
