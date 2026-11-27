import { decideInviteResult, findInviteSendRefusal, type InviteeFacts, listInviteeIdsOnce } from './invite-rules';
import type { RoomFacts } from './room-rules';

const T0 = new Date('2026-11-27T20:00:00.000Z');
const room = (overrides: Partial<RoomFacts> = {}): RoomFacts => ({
  status: 'LOBBY',
  hostUserId: 'host',
  members: [
    { userId: 'host', joinedAt: T0 },
    { userId: 'ali', joinedAt: T0 },
  ],
  maxPlayers: 3,
  expiresAt: new Date(T0.getTime() + 60_000),
  ...overrides,
});
const friend = (overrides: Partial<InviteeFacts> = {}): InviteeFacts => ({
  inviteeId: 'omar',
  isFriendOfInviter: true,
  isBlockedWithAnyMember: false,
  hasPendingInvite: false,
  ...overrides,
});

describe('sending room invites', () => {
  it('is allowed in the lobby with a free seat', () => {
    expect(findInviteSendRefusal(room())).toBeNull();
  });

  it('is refused while the room plays a battle, or when it is full', () => {
    expect(findInviteSendRefusal(room({ status: 'IN_BATTLE' }))).toBe('ROOM_NOT_IN_LOBBY');
    expect(findInviteSendRefusal(room({ maxPlayers: 2 }))).toBe('ROOM_FULL');
  });

  it('lists every invited id once, in the order sent', () => {
    expect(listInviteeIdsOnce(['omar', 'karim', 'omar'])).toEqual(['omar', 'karim']);
  });
});

describe('the result for one invitee', () => {
  it('invites a friend who has no live invite yet', () => {
    expect(decideInviteResult(room(), 'host', friend())).toBe('INVITED');
  });

  it('does not send a second invite while the first one waits', () => {
    expect(decideInviteResult(room(), 'host', friend({ hasPendingInvite: true }))).toBe('ALREADY_INVITED');
  });

  it('says when the friend is already in the room', () => {
    expect(decideInviteResult(room(), 'host', friend({ inviteeId: 'ali' }))).toBe('ALREADY_MEMBER');
  });

  it('gives one answer for not a friend, blocked and yourself, so a block stays invisible', () => {
    expect(decideInviteResult(room(), 'host', friend({ isFriendOfInviter: false }))).toBe('NOT_AVAILABLE');
    expect(decideInviteResult(room(), 'host', friend({ isBlockedWithAnyMember: true }))).toBe('NOT_AVAILABLE');
    expect(decideInviteResult(room(), 'host', friend({ inviteeId: 'host' }))).toBe('NOT_AVAILABLE');
  });

  it('answers NOT_AVAILABLE for a blocked friend even when an invite already waits', () => {
    const blocked = friend({ isBlockedWithAnyMember: true, hasPendingInvite: true });
    expect(decideInviteResult(room(), 'host', blocked)).toBe('NOT_AVAILABLE');
  });
});
