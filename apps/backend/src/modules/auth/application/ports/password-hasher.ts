export interface PasswordHasher {
  hash(password: string): Promise<string>;
  isMatch(passwordHash: string, password: string): Promise<boolean>;
  /** The hash was made with other settings than today's, so a good login should replace it. */
  isOutdated(passwordHash: string): boolean;
}

export const PASSWORD_HASHER = Symbol('PASSWORD_HASHER');
