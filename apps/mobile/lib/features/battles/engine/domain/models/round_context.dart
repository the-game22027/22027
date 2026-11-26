/// What a game's reducer may know about the battle besides its round: who is playing and who
/// "you" are, so it can tell your own private data from everyone's.
class RoundContext {
  const RoundContext({
    required this.youParticipantId,
    required this.participantIds,
    required this.activeParticipantIds,
  });

  final String youParticipantId;
  final List<String> participantIds;

  /// The players who have not forfeited.
  final List<String> activeParticipantIds;
}
