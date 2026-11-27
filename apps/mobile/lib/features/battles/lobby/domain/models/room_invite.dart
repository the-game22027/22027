/// In-app room invites (`03` §3.6, API `RoomInvite`): a friend invited you to their room.
library;

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

/// An invite as you receive it. Accept it by joining with [code]; it stops showing at
/// [expiresAt], or earlier when `room:invite-cancelled` arrives.
class RoomInvite {
  const RoomInvite({
    required this.inviteId,
    required this.roomId,
    required this.code,
    required this.inviteUrl,
    required this.inviter,
    required this.segments,
    required this.memberCount,
    required this.maxPlayers,
    required this.expiresAt,
  });

  final String inviteId;
  final String roomId;
  final String code;
  final String inviteUrl;
  final PublicUser inviter;

  /// The room's games in order, to show what you are invited to play.
  final List<RoomSegment> segments;
  final int memberCount;
  final int maxPlayers;
  final DateTime expiresAt;

  bool hasExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}

/// What happened to one invited friend. [notAvailable] covers not a friend, a block and a
/// deleted account alike, so a block never shows.
enum InviteResult { invited, alreadyInvited, alreadyMember, notAvailable }

class InviteOutcome {
  const InviteOutcome({required this.userId, required this.result});

  final String userId;
  final InviteResult result;
}

InviteResult findInviteResultByCode(String code) => switch (code) {
  'INVITED' => InviteResult.invited,
  'ALREADY_INVITED' => InviteResult.alreadyInvited,
  'ALREADY_MEMBER' => InviteResult.alreadyMember,
  _ => InviteResult.notAvailable,
};
