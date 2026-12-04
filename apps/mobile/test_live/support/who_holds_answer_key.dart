/// Looks up eligible players in the dev bundle so the live WHO_HOLDS test can type real players
/// matching the server's drawn condition pairs. The server still judges every pick and guess.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';

import 'game_types.dart';
import 'live_room.dart';

Future<void> dropAndResyncWhoHolds(LiveRoomSeat seat) async {
  seat.hasDroppedSocket = true;
  seat.controller.disconnect();
  await Future<void>.delayed(const Duration(seconds: 1));
  seat.controller.connect();
  await seat.waitFor((s) => s.connection == BattleSocketStatus.connected);
  expect(
    await seat.controller.resynchronizeBattle(),
    isA<BattleCommandAccepted>(),
  );
}

List<String> whoHoldsCondIds(LiveRoomSeat seat) => seat
    .roundAs<WhoHoldsRound>()
    .pendingConditions!
    .conditions
    .map((c) => c.id)
    .toList();

Future<String> pickAcceptedWhoHolds(
  LiveRoomSeat seat,
  WhoHoldsAnswerKey key,
  Set<String> taken,
) async {
  final tried = <String>[];
  for (final name in key.findMatchingPlayers(
    whoHoldsCondIds(seat),
    exclude: taken,
  )) {
    final res = await seat.controller.whoHolds.pickCard(name);
    if (res.accepted) {
      taken.add(name);
      return name;
    }
    tried.add('$name:${res.refusalCode}');
    if (tried.length >= 8) break;
  }
  fail('${seat.label} could not pick for ${whoHoldsCondIds(seat)}: $tried');
}

const _bundleCandidates = [
  '../../data/bundles/dev-0017',
  '../../data/bundles/dev-0018',
];

class _IndexedPlayer {
  const _IndexedPlayer({
    required this.name,
    required this.popularity,
    required this.conditions,
  });

  final String name;
  final int popularity;
  final Set<String> conditions;
}

class WhoHoldsAnswerKey {
  WhoHoldsAnswerKey._(this._players);

  final List<_IndexedPlayer> _players;

  static WhoHoldsAnswerKey? _cached;

  static WhoHoldsAnswerKey load() => _cached ??= _loadBundle();

  List<String> findMatchingPlayers(
    List<String> conditionIds, {
    Set<String> exclude = const {},
  }) => [
    for (final player in _players)
      if (!exclude.contains(player.name) &&
          conditionIds.every(player.conditions.contains))
        player.name,
  ];

  String findFailingPlayer(
    List<String> conditionIds, {
    Set<String> exclude = const {},
  }) {
    for (final player in _players) {
      if (exclude.contains(player.name)) continue;
      if (conditionIds.any((id) => !player.conditions.contains(id))) {
        return player.name;
      }
    }
    throw StateError('No eligible player fails $conditionIds');
  }

  String findDifferentPlayer(String secretName) {
    for (final player in _players) {
      if (player.name != secretName) return player.name;
    }
    throw StateError('No player distinct from $secretName');
  }
}

WhoHoldsAnswerKey _loadBundle() {
  final folder = _bundleCandidates.firstWhere(
    (path) => Directory(path).existsSync(),
    orElse: () => throw StateError('No dev-0018 or dev-0017 bundle found'),
  );
  Iterable<Map<String, Object?>> readLines(String file) => File('$folder/$file')
      .readAsLinesSync()
      .where((line) => line.trim().isNotEmpty)
      .map((line) => jsonDecode(line) as Map<String, Object?>);

  final namesByRef = <String, ({String name, int popularity})>{};
  final nameCounts = <String, int>{};
  for (final entity in readLines('catalog.jsonl')) {
    if (entity['kind'] != 'PLAYER') continue;
    final name = (entity['names']! as Map<String, Object?>)['en'] as String?;
    if (name == null || name.trim().isEmpty) continue;
    namesByRef[entity['externalRef']! as String] = (
      name: name,
      popularity: (entity['popularity'] as num?)?.toInt() ?? 0,
    );
    nameCounts[name] = (nameCounts[name] ?? 0) + 1;
  }

  final players = <_IndexedPlayer>[];
  for (final row in readLines('player-facts.jsonl')) {
    if (row['eligible'] != true) continue;
    final info = namesByRef[row['externalRef']! as String];
    if (info == null || nameCounts[info.name] != 1) continue;
    final profile = row['profile']! as Map<String, Object?>;
    final conditions = <String>{
      for (final card in (row['cards']! as List<Object?>).cast<String>()) card,
      if (profile['worldCupStatus'] == 'CHAMPION') 'honour:world-cup-champion',
      if (((profile['uclTitles'] as num?)?.toInt() ?? 0) >= 1)
        'honour:ucl-winner',
      if (((profile['ballonDor'] as num?)?.toInt() ?? 0) >= 1)
        'honour:ballon-dor',
    };
    players.add(
      _IndexedPlayer(
        name: info.name,
        popularity: info.popularity,
        conditions: conditions,
      ),
    );
  }
  players.sort((a, b) => b.popularity.compareTo(a.popularity));
  return WhoHoldsAnswerKey._(players);
}
