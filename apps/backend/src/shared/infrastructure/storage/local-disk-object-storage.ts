import { mkdir, unlink, writeFile } from 'node:fs/promises';
import { dirname, resolve, sep } from 'node:path';
import {
  assertSafeObjectKey,
  extractManagedObjectKey,
  type ObjectStorage,
  type PutObjectInput,
} from './object-storage';

/**
 * Local-filesystem object storage for development and tests (ADR-0041). Files are served by the
 * API process under `/media/*` when `STORAGE_DRIVER=local`.
 */
export class LocalDiskObjectStorage implements ObjectStorage {
  private readonly rootDir: string;

  constructor(
    rootDir: string,
    private readonly publicBaseUrl: string,
  ) {
    this.rootDir = resolve(rootDir);
  }

  async put(input: PutObjectInput): Promise<string> {
    assertSafeObjectKey(input.key);
    const fullPath = this.resolvePath(input.key);
    await mkdir(dirname(fullPath), { recursive: true });
    await writeFile(fullPath, input.body);
    return `${this.publicBaseUrl}/${input.key}`;
  }

  async delete(key: string): Promise<void> {
    assertSafeObjectKey(key);
    const fullPath = this.resolvePath(key);
    try {
      await unlink(fullPath);
    } catch (error) {
      if ((error as NodeJS.ErrnoException).code === 'ENOENT') return;
      throw error;
    }
  }

  keyFromPublicUrl(url: string): string | null {
    return extractManagedObjectKey(this.publicBaseUrl, url);
  }

  private resolvePath(key: string): string {
    const fullPath = resolve(this.rootDir, key);
    if (!fullPath.startsWith(`${this.rootDir}${sep}`)) {
      throw new Error(`Object storage path escapes root: ${key}`);
    }
    return fullPath;
  }
}
