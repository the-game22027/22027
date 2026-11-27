/** In-app room invites (03 §3.6): pure checks the invite service runs inside the room lock. No I/O, no clock reads. */

import type { RoomFacts } from './room-rules';
import { isMemberOfRoom } from './room-rules';

export type InviteStatus = 'PENDING' | 'ACCEPTED' | 'DECLINED' | 'EXPIRED';

/** One result per invited id, so one bad id never fails the others (API.md §6.7). */
export type InviteResult = 'INVITED' | 'ALREADY_INVITED' | 'ALREADY_MEMBER' | 'NOT_AVAILABLE';

export type InviteSendRefusal = 'ROOM_NOT_IN_LOBBY' | 'ROOM_FULL';

/** What the service learned about one invitee before deciding. */
export interface InviteeFacts {
  inviteeId: string;
  /** A mutual friend of the inviter, with an active account. */
  isFriendOfInviter: boolean;
  /** A block in either direction with any active member. */
  isBlockedWithAnyMember: boolean;
  /** A live invite to this room already waits for them. */
  hasPendingInvite: boolean;
}

/** Null when a member may send invites now: the room is in its lobby and has a free seat. */
export function findInviteSendRefusal(room: RoomFacts): InviteSendRefusal | null {
  if (room.status !== 'LOBBY') return 'ROOM_NOT_IN_LOBBY';
  if (room.members.length >= room.maxPlayers) return 'ROOM_FULL';
  return null;
}

/**
 * The result for one invitee. Not a friend, blocked and yourself all answer NOT_AVAILABLE, so the answer never
 * tells the inviter that someone blocked them (03 §7.1).
 */
export function decideInviteResult(room: RoomFacts, inviterId: string, invitee: InviteeFacts): InviteResult {
  if (invitee.inviteeId === inviterId) return 'NOT_AVAILABLE';
  if (isMemberOfRoom(room, invitee.inviteeId)) return 'ALREADY_MEMBER';
  if (!invitee.isFriendOfInviter || invitee.isBlockedWithAnyMember) return 'NOT_AVAILABLE';
  if (invitee.hasPendingInvite) return 'ALREADY_INVITED';
  return 'INVITED';
}

/** The invited ids once each, in the order sent. */
export const listInviteeIdsOnce = (userIds: readonly string[]): string[] => [...new Set(userIds)];
