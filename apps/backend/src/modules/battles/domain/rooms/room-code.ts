/** 31 symbols without look-alikes (no 0/O, 1/I/L): about 887 million 6-character codes (03 §3.4 step 1). */
export const ROOM_CODE_ALPHABET = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
export const ROOM_CODE_LENGTH = 6;

/** A room code from `randomIndex(n)`, which must return a uniform integer in [0, n) from a CSPRNG. */
export function generateRoomCode(randomIndex: (exclusiveMax: number) => number): string {
  let code = '';
  for (let index = 0; index < ROOM_CODE_LENGTH; index += 1) {
    code += ROOM_CODE_ALPHABET[randomIndex(ROOM_CODE_ALPHABET.length)];
  }
  return code;
}

/** What a player typed, as stored: trimmed, inner spaces removed, upper case. */
export function normalizeRoomCode(typed: string): string {
  return typed.replace(/\s+/g, '').toUpperCase();
}

/** The link that opens a room in the app, or the fallback page without it (03 §3.6). It holds only the code. */
export const buildRoomInviteUrl = (baseUrl: string, code: string): string => `${baseUrl}/r/${code}`;
