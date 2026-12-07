import sharp from 'sharp';
import { InvalidAvatarImageError } from '../domain/user-errors';
import { SharpAvatarImageProcessor } from './sharp-avatar-processor';

describe('SharpAvatarImageProcessor', () => {
  const processor = new SharpAvatarImageProcessor();

  it('crops a rectangular PNG into a 256x256 WebP and strips EXIF metadata', async () => {
    const input = await sharp({
      create: { width: 400, height: 200, channels: 3, background: { r: 255, g: 178, b: 26 } },
    })
      .withExif({ IFD0: { Make: 'SecretCamera' } })
      .jpeg()
      .toBuffer();

    const processed = await processor.process(input);
    const meta = await sharp(processed.body).metadata();

    expect(processed.contentType).toBe('image/webp');
    expect(meta.format).toBe('webp');
    expect(meta.width).toBe(256);
    expect(meta.height).toBe(256);
    expect(meta.exif).toBeUndefined();
  });

  it('rejects SVG markup even though sharp can rasterize SVG', async () => {
    const svg = Buffer.from(
      '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><script>alert(1)</script></svg>',
    );
    await expect(processor.process(svg)).rejects.toBeInstanceOf(InvalidAvatarImageError);
  });

  it.each([Buffer.alloc(0), Buffer.from('not an image at all')])('rejects invalid input', async (bad) => {
    await expect(processor.process(bad)).rejects.toBeInstanceOf(InvalidAvatarImageError);
  });
});
