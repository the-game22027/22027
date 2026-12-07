import { mkdtemp, readFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { LocalDiskObjectStorage } from './local-disk-object-storage';

describe('LocalDiskObjectStorage', () => {
  let dir: string;
  let storage: LocalDiskObjectStorage;

  beforeEach(async () => {
    dir = await mkdtemp(join(tmpdir(), 'the-game-storage-'));
    storage = new LocalDiskObjectStorage(dir, 'http://localhost:3000/media');
  });

  afterEach(async () => {
    await rm(dir, { recursive: true, force: true });
  });

  it('writes, reads back, and deletes an object cleanly', async () => {
    const key = 'avatars/user-1/photo-1.webp';
    const url = await storage.put({ key, body: Buffer.from('webp-bytes'), contentType: 'image/webp' });

    expect(url).toBe('http://localhost:3000/media/avatars/user-1/photo-1.webp');
    expect(storage.keyFromPublicUrl(url)).toBe(key);
    expect((await readFile(join(dir, key))).toString()).toBe('webp-bytes');

    await storage.delete(key);
    // Deleting again is a no-op.
    await expect(storage.delete(key)).resolves.toBeUndefined();
  });

  it('ignores URLs outside its managed prefix', () => {
    expect(storage.keyFromPublicUrl('https://lh3.googleusercontent.com/a/photo')).toBeNull();
    expect(storage.keyFromPublicUrl('http://localhost:3000/media/../etc/passwd')).toBeNull();
  });

  it.each(['../escape.webp', '/leading.webp', 'avatars//double.webp', 'avatars/noext', 'UPPER.webp'])(
    'rejects unsafe object key (%s)',
    async (badKey) => {
      await expect(storage.put({ key: badKey, body: Buffer.from('x'), contentType: 'image/webp' })).rejects.toThrow(
        /Unsafe object storage key/,
      );
    },
  );
});
