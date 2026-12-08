import { isKnockoutRound } from './competition-round';

describe('isKnockoutRound', () => {
  it.each(['Matchday 5', 'Regular Season - 12', 'League Stage - 3', 'LEAGUE_STAGE', 'GROUP_STAGE', 'Round 4'])(
    'reads %s as a league round',
    (label) => expect(isKnockoutRound(label)).toBe(false),
  );

  it.each(['PLAYOFFS', 'LAST_16', 'Round of 16', 'Quarter-finals', 'SEMI_FINALS', 'Final', 'Knockout Round Play-offs'])(
    'reads %s as a knockout round',
    (label) => expect(isKnockoutRound(label)).toBe(true),
  );

  it('treats an unknown round as a league round', () => {
    expect(isKnockoutRound(null)).toBe(false);
  });
});
