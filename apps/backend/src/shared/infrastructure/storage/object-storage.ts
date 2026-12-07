export const OBJECT_STORAGE = Symbol('OBJECT_STORAGE');

export interface PutObjectInput {
  /** Slash-separated relative key without leading slash, e.g. `avatars/<userId>/<uuid>.webp`. */
  readonly key: string;
  readonly body: Buffer;
  readonly contentType: string;
  readonly cacheControl?: string;
}

/** Port for storing and serving immutable binary assets such as profile avatars (ADR-0041). */
export interface ObjectStorage {
  /** Writes the object and returns its public URL. */
  put(input: PutObjectInput): Promise<string>;
  /** Deletes the object if present; missing objects are ignored. */
  delete(key: string): Promise<void>;
  /** Returns the managed object key if [url] belongs to this storage, otherwise `null`. */
  keyFromPublicUrl(url: string): string | null;
}

const SAFE_OBJECT_KEY = /^[a-z0-9][a-z0-9/_-]*\.[a-z0-9]{1,8}$/;

export function assertSafeObjectKey(key: string): void {
  if (!SAFE_OBJECT_KEY.test(key) || key.includes('..') || key.includes('//')) {
    throw new Error(`Unsafe object storage key: ${key}`);
  }
}

export function extractManagedObjectKey(publicBaseUrl: string, candidateUrl: string): string | null {
  const prefix = `${publicBaseUrl}/`;
  if (!candidateUrl.startsWith(prefix)) return null;
  const key = candidateUrl.slice(prefix.length);
  if (!SAFE_OBJECT_KEY.test(key) || key.includes('..') || key.includes('//')) return null;
  return key;
}
