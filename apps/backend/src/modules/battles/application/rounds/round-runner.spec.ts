import type { LiveParticipant } from '../live-participant';
import { type EntityNames, entityRef } from './round-runner';

const viewer = { locale: 'ar' } as LiveParticipant;

describe('entityRef', () => {
  const names: EntityNames = new Map([
    ['club', { en: 'Real Madrid', ar: 'ريال مدريد', logoUrl: 'https://example.com/real.svg' }],
    ['player', { en: 'Nani', ar: 'ناني' }],
  ]);

  it('adds the logo when the entity has one', () => {
    expect(entityRef(names, 'club', viewer)).toEqual({
      entityId: 'club',
      name: 'ريال مدريد',
      logoUrl: 'https://example.com/real.svg',
    });
  });

  it('leaves logoUrl out when the entity has none, or is unknown', () => {
    expect(entityRef(names, 'player', viewer)).toEqual({ entityId: 'player', name: 'ناني' });
    expect(entityRef(names, 'missing', viewer)).toEqual({ entityId: 'missing', name: '' });
  });
});
