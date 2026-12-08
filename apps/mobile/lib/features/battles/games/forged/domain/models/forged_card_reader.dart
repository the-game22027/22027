import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';

/// `ForgedCard` of `WEBSOCKET.md` §4.3: `{ title, date, home, away, homeLogoUrl?, awayLogoUrl?, score, goals, lineups }`.
ForgedCard readForgedCard(JsonObjectReader card) {
  final score = card.readObject('score');
  final shootout = score.readOptionalObject('shootout');
  final goals = card.readObjectList('goals');
  final lineups = card.readObject('lineups');
  return ForgedCard(
    title: card.readString('title'),
    date: card.readOptionalString('date'),
    home: readEntityRef(card.readObject('home')),
    away: readEntityRef(card.readObject('away')),
    homeLogoUrl: card.readOptionalString('homeLogoUrl'),
    awayLogoUrl: card.readOptionalString('awayLogoUrl'),
    homeGoals: score.readInt('home'),
    awayGoals: score.readInt('away'),
    isExtraTime: score.readOptionalBool('extraTime') ?? false,
    shootoutHome: shootout?.readInt('home'),
    shootoutAway: shootout?.readInt('away'),
    goals: [
      for (final (index, goal) in goals.indexed)
        ForgedGoal(
          index: index,
          minute: goal.readInt('minute'),
          team: goal.readString('team') == 'HOME'
              ? ForgedTeam.home
              : ForgedTeam.away,
          scorer: readEntityRef(goal.readObject('scorer')),
          assist: switch (goal.readOptionalObject('assist')) {
            final assist? => readEntityRef(assist),
            null => null,
          },
          isPenalty: goal.readOptionalBool('penalty') ?? false,
          isOwnGoal: goal.readOptionalBool('ownGoal') ?? false,
        ),
    ],
    homeLineup: _readLineup(lineups.readObject('home')),
    awayLineup: _readLineup(lineups.readObject('away')),
  );
}

ForgedLineup _readLineup(JsonObjectReader side) => ForgedLineup(
  starters: [
    for (final starter in side.readObjectList('starters'))
      ForgedStarter(
        slotId: starter.readString('slotId'),
        player: readEntityRef(starter.readObject('player')),
        shirtNumber: starter.readOptionalInt('shirtNumber'),
        line: starter.readString('line'),
        isCaptain: starter.readOptionalBool('captain') ?? false,
      ),
  ],
  bench: [
    for (final player in side.readObjectList('bench')) readEntityRef(player),
  ],
  benchLines: [
    for (final player in side.readObjectList('bench'))
      player.readOptionalString('line'),
  ],
  benchRoles: [
    for (final player in side.readObjectList('bench'))
      player.readOptionalString('role'),
  ],
);

/// A card that may be missing or null in a snapshot.
ForgedCard? readOptionalForgedCard(JsonObjectReader data, String key) =>
    switch (data.readOptionalObject(key)) {
      final card? => readForgedCard(card),
      null => null,
    };
