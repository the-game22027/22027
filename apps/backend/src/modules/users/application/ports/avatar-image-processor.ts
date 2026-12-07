export const AVATAR_IMAGE_PROCESSOR = Symbol('AVATAR_IMAGE_PROCESSOR');

export interface ProcessedAvatar {
  readonly body: Buffer;
  readonly contentType: 'image/webp';
  readonly ext: 'webp';
}

/** Validates, auto-orients, center-crops, strips metadata, and encodes an uploaded profile photo. */
export interface AvatarImageProcessor {
  process(raw: Buffer): Promise<ProcessedAvatar>;
}
