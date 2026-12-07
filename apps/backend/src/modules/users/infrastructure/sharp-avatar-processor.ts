import { Injectable } from '@nestjs/common';
import sharp from 'sharp';
import type { AvatarImageProcessor, ProcessedAvatar } from '../application/ports/avatar-image-processor';
import { InvalidAvatarImageError } from '../domain/user-errors';

const ALLOWED_FORMATS = new Set(['jpeg', 'png', 'webp', 'heif', 'gif', 'avif']);
const AVATAR_SIZE_PX = 256;
const MAX_INPUT_PIXELS = 25_000_000;

/**
 * Decodes raster image bytes with sharp (rejecting SVG, documents, and pixel bombs), strips all
 * EXIF/IPTC/XMP metadata, center-crops to 256×256, and re-encodes as WebP (ADR-0041).
 */
@Injectable()
export class SharpAvatarImageProcessor implements AvatarImageProcessor {
  async process(raw: Buffer): Promise<ProcessedAvatar> {
    if (raw.length === 0) throw new InvalidAvatarImageError();
    try {
      const image = sharp(raw, { limitInputPixels: MAX_INPUT_PIXELS, failOn: 'error' });
      const metadata = await image.metadata();
      if (!metadata.format || !ALLOWED_FORMATS.has(metadata.format)) {
        throw new InvalidAvatarImageError();
      }
      const body = await image
        .rotate()
        .resize(AVATAR_SIZE_PX, AVATAR_SIZE_PX, { fit: 'cover', position: 'centre' })
        .webp({ quality: 82 })
        .toBuffer();
      return { body, contentType: 'image/webp', ext: 'webp' };
    } catch (error) {
      if (error instanceof InvalidAvatarImageError) throw error;
      throw new InvalidAvatarImageError();
    }
  }
}
