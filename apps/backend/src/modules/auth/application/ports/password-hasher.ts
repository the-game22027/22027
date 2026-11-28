export interface PasswordHasher {
  hash(password: string): Promise<string>;
  isMatch(passwordHash: string, password: string): Promise<boolean>;
}

export const PASSWORD_HASHER = Symbol('PASSWORD_HASHER');
