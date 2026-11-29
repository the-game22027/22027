import { createHash, randomBytes } from 'node:crypto';

// Same shape as a refresh token: 256 random bits, so a fast hash is enough to store it.
export function generateKnownDeviceToken(): { token: string; hash: Uint8Array<ArrayBuffer> } {
  const token = randomBytes(32).toString('base64url');
  return { token, hash: hashKnownDeviceToken(token) };
}

export function hashKnownDeviceToken(token: string): Uint8Array<ArrayBuffer> {
  return createHash('sha256').update(token, 'utf8').digest();
}
