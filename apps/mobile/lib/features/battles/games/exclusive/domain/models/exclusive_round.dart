import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';

/// [revealing] only comes from a snapshot taken during the reveal hold; a live app gets the
/// reveal in `round:result` instead (`08` §23.5).
enum ExclusivePhase { picking, writing, revealing }

/// An `EXCLUSIVE` round (`08` §23): the captain picks a list, everyone writes in secret, then
/// the reveal. [entries] are your own slots only.
class ExclusiveRound extends CurrentRound {
  const ExclusiveRound({
    required int roundNo,
    required this.captainId,
    required this.order,
    required this.lists,
    this.pickDeadlineAt,
    this.phase = ExclusivePhase.picking,
    this.picked,
    this.progressByParticipant = const {},
    this.entries = const [],
    this.reveal,
  }) : super(roundNo);

  final String captainId;

  /// The captain order of the whole battle.
  final List<String> order;

  /// The three lists to pick from.
  final List<ExclusiveListOption> lists;

  /// Null in a snapshot taken after the pick.
  final DateTime? pickDeadlineAt;
  final ExclusivePhase phase;
  final ExclusivePickedList? picked;
  final Map<String, ExclusiveProgress> progressByParticipant;
  final List<ExclusiveEntry> entries;
  final ExclusiveReveal? reveal;

  ExclusiveProgress progressOf(String participantId) =>
      progressByParticipant[participantId] ?? ExclusiveProgress.nothingYet;

  /// Your own entry in [slot], or null while it is empty.
  ExclusiveEntry? entryInSlot(int slot) =>
      entries.where((entry) => entry.slot == slot).firstOrNull;

  /// How many reads you have put in; compare with [ExclusivePickedList.readsPerRound].
  int get readsUsed =>
      entries.where((entry) => entry.kind == ExclusiveEntryKind.read).length;

  ExclusiveRound copyWith({
    ExclusivePhase? phase,
    ExclusivePickedList? picked,
    Map<String, ExclusiveProgress>? progressByParticipant,
    List<ExclusiveEntry>? entries,
  }) => ExclusiveRound(
    roundNo: roundNo,
    captainId: captainId,
    order: order,
    lists: lists,
    pickDeadlineAt: pickDeadlineAt,
    phase: phase ?? this.phase,
    picked: picked ?? this.picked,
    progressByParticipant: progressByParticipant ?? this.progressByParticipant,
    entries: entries ?? this.entries,
    reveal: reveal,
  );
}
