/// What one row of the reveal says (`WEBSOCKET.md` §4.3, `08` §23.1 step 3).
enum ExclusiveRowKind {
  /// A name in the list that nobody else wrote.
  exclusive,

  /// A name in the list that others wrote too.
  clash,

  /// An exclusive that a read took away.
  burned,

  /// A name not in the list.
  wrong,
  readHit,
  readMiss,

  /// A kind this app does not know yet; shown without a label.
  unknown,
}

/// One row, played in the order the server sends. [participantIds] are the writers (the reader
/// for a read); [pointsByParticipant] is what each of them got from this row.
class ExclusiveRevealRow {
  const ExclusiveRevealRow({
    required this.kind,
    required this.participantIds,
    required this.pointsByParticipant,
    this.entityName,
    this.targetId,
  });

  final ExclusiveRowKind kind;

  /// The matched name; for a wrong entry only when the server allows it (`showWrongAnswers`).
  final String? entityName;
  final List<String> participantIds;

  /// The friend a read was aimed at.
  final String? targetId;
  final Map<String, int> pointsByParticipant;
}

/// The whole reveal of a round (`round:result.reveal`): the rows, then names nobody wrote.
class ExclusiveReveal {
  const ExclusiveReveal({
    required this.rows,
    required this.unsaidNames,
    this.list,
    this.title,
    this.nextRoundAt,
  });

  final int? list;
  final String? title;
  final List<ExclusiveRevealRow> rows;
  final List<String> unsaidNames;

  /// When the next round starts; the reveal plays before it.
  final DateTime? nextRoundAt;
}
