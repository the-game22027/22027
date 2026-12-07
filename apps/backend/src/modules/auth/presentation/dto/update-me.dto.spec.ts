import { plainToInstance } from 'class-transformer';
import { validateSync } from 'class-validator';
import { UpdateMeDto } from './update-me.dto';

const validate = (payload: Record<string, unknown>) => validateSync(plainToInstance(UpdateMeDto, payload));

describe('UpdateMeDto', () => {
  it('accepts an omitted avatarUrl', () => {
    expect(validate({ displayName: 'Mo Salah' })).toEqual([]);
  });

  it('accepts null avatarUrl to clear the avatar', () => {
    expect(validate({ avatarUrl: null })).toEqual([]);
  });

  it.each([
    'https://example.com/avatar.png',
    'https://lh3.googleusercontent.com/a/fake',
    'http://not-https.example/a.png',
    '',
    123,
  ])('rejects arbitrary non-null avatarUrl (%j)', (avatarUrl) => {
    const errors = validate({ avatarUrl });
    expect(errors).toEqual(expect.arrayContaining([expect.objectContaining({ property: 'avatarUrl' })]));
  });
});
