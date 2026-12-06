/**
 * League rounds as the providers name them: `Matchday 5` (football-data.org), `Regular Season - 12` and
 * `League Stage - 3` (API-Football), `Round 4` (the mock). Any other named round is a knockout round.
 */
const LEAGUE_ROUND = /matchday|regular[ _]season|league[ _](stage|phase)|group|^round \d+$/i;

/** True for a named round outside the league or group phase; an unknown round counts as a league round. */
export function isKnockoutRound(roundLabel: string | null): boolean {
  return roundLabel !== null && !LEAGUE_ROUND.test(roundLabel.trim());
}
