export interface KnownDevice {
  readonly id: string;
  readonly failedAttempts: number;
}

export interface KnownDeviceRepository {
  findForUser(userId: string, tokenHash: Uint8Array<ArrayBuffer>): Promise<KnownDevice | null>;
  /** Also forgets the oldest devices past `keepAtMost`, so the table cannot grow without end. */
  create(device: {
    id: string;
    userId: string;
    tokenHash: Uint8Array<ArrayBuffer>;
    now: Date;
    keepAtMost: number;
  }): Promise<void>;
  /** Adds one wrong password atomically and returns the new count. */
  countFailedAttempt(deviceId: string): Promise<number>;
  forget(deviceId: string): Promise<void>;
  forgetAllForUser(userId: string): Promise<void>;
  recordSuccess(deviceId: string, now: Date): Promise<void>;
}

export const KNOWN_DEVICE_REPOSITORY = Symbol('KNOWN_DEVICE_REPOSITORY');
