export const ROOM_INVITE_REPOSITORY = Symbol('ROOM_INVITE_REPOSITORY');

/** A pending invite (02 §4.8 `battle_room_invites`). */
export interface StoredInvite {
  id: string;
  roomId: string;
  inviterId: string;
  inviteeId: string;
  createdAt: Date;
  expiresAt: Date;
}

/**
 * In-app room invites (03 §3.6). An invite past `expiresAt` counts as ended on every read, so no timer runs; the
 * rows are marked EXPIRED when the room sends again or ends.
 */
export interface RoomInviteRepository {
  /** Marks this room's overdue invites EXPIRED, so a fresh one can be sent to the same friend. */
  expireOverdueInvitesOfRoom(roomId: string, now: Date): Promise<void>;
  /** Of these invitees, the ones with a pending invite to the room. */
  findInviteeIdsWithPendingInvite(roomId: string, inviteeIds: readonly string[]): Promise<Set<string>>;
  /** Inserts the invites and their `RoomInviteSent` outbox events (01 §6.2) in the caller's transaction. */
  insertInvites(invites: readonly StoredInvite[]): Promise<void>;
  /** The invitee's pending invites, not expired, to rooms still in their lobby, newest first. */
  findWaitingInvitesOfInvitee(inviteeId: string, now: Date): Promise<StoredInvite[]>;
  /** DECLINED, when the invite is the invitee's and still pending; nothing otherwise. */
  declineInvite(inviteId: string, inviteeId: string, now: Date): Promise<void>;
  /** ACCEPTED: the invitee joined the room (called inside the join's transaction). */
  acceptPendingInvitesOfRoom(roomId: string, inviteeId: string, now: Date): Promise<void>;
  /** EXPIRED: the room closed or started a battle. Returns the invites it ended, to tell their invitees. */
  endPendingInvitesOfRoom(roomId: string): Promise<{ id: string; inviteeId: string }[]>;
}
