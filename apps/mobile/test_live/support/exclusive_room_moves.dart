/// What the three players of the EXCLUSIVE room test write, and what the reveal must show.
/// The names come from `ExclusiveAnswerKey`; the server still judges everything.
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/actions/exclusive_actions.dart';

import 'game_types.dart';
import 'live_room.dart';

const notAPlayerName = 'Zxqv Wvbn Klmp';

/// Round 1: [a] writes N0 (to be burned) and N1 (a clash); [b] writes N1, N2 and reads [a] with
/// N0; [c] writes N3 and a name that is no player. [c] drops its socket while writing.
Future<void> writeRoundOne(
  LiveRoomSeat a,
  LiveRoomSeat b,
  LiveRoomSeat c,
  List<String> n,
) async {
  await _write(a, [n[0], n[1]]);
  await _write(b, [n[1], n[2]]);
  final read = await b.controller.exclusive.readFriend(a.participantId, n[0]);
  expect(read, isA<BattleCommandAccepted>());
  expect(b.roundAs<ExclusiveRound>().readsUsed, 1);
  // A second read only re-aims the one in the read slot (`readsPerRound` is 1), so it is not tried.

  await _write(c, [n[3], notAPlayerName]);
  await _dropSocketAndResync(c);
  final restored = c.roundAs<ExclusiveRound>();
  expect(restored.phase, ExclusivePhase.writing);
  expect(restored.entries.map((entry) => entry.text), [n[3], notAPlayerName]);
  expect(restored.progressOf(a.participantId).filled, 2);
  expect(restored.progressOf(b.participantId).filled, 3);
  // Nobody's text but your own is ever in your round.
  for (final seat in [a, b, c]) {
    final own = seat.roundAs<ExclusiveRound>().entries.length;
    expect(
      own,
      seat == a
          ? 2
          : seat == b
          ? 3
          : 2,
      reason: '${seat.label} sees only its own',
    );
  }
  expect(
    (await b.controller.resynchronizeBattle()),
    isA<BattleCommandAccepted>(),
  );
  expect(b.roundAs<ExclusiveRound>().entries, hasLength(3));
}

Future<void> _write(LiveRoomSeat seat, List<String> texts) async {
  for (final (slot, text) in texts.indexed) {
    expect(
      await seat.controller.exclusive.writeName(slot, text),
      isA<BattleCommandAccepted>(),
    );
  }
  expect(
    seat.roundAs<ExclusiveRound>().entries.map((entry) => entry.text),
    texts,
  );
}

Future<void> writeOneNameEach(
  List<LiveRoomSeat> seats,
  List<String> names,
) async {
  for (final (index, seat) in seats.indexed) {
    await _write(seat, [names[index]]);
  }
}

Future<void> _dropSocketAndResync(LiveRoomSeat seat) async {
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

void expectRoundOneReveal(
  ExclusiveReveal reveal,
  LiveRoomSeat a,
  LiveRoomSeat b,
  LiveRoomSeat c,
  List<String> n,
) {
  final kinds = reveal.rows.map((row) => row.kind).toList();
  // B's N2 and C's N3 are exclusives; N0 was A's exclusive until B's read burned it.
  const expectedCounts = {
    ExclusiveRowKind.clash: 1,
    ExclusiveRowKind.exclusive: 2,
    ExclusiveRowKind.burned: 1,
    ExclusiveRowKind.wrong: 1,
    ExclusiveRowKind.readHit: 1,
  };
  for (final MapEntry(key: kind, value: count) in expectedCounts.entries) {
    expect(
      kinds.where((k) => k == kind),
      hasLength(count),
      reason: '$kind in $kinds',
    );
  }
  expect(
    kinds.indexOf(ExclusiveRowKind.wrong),
    lessThan(kinds.indexOf(ExclusiveRowKind.readHit)),
  );
  final hit = reveal.rows.firstWhere(
    (row) => row.kind == ExclusiveRowKind.readHit,
  );
  expect(hit.participantIds, [b.participantId]);
  expect(hit.targetId, a.participantId);
  expect(hit.pointsByParticipant[b.participantId], 3);
  final burned = reveal.rows.firstWhere(
    (row) => row.kind == ExclusiveRowKind.burned,
  );
  expect(burned.participantIds, [a.participantId]);
  final clash = reveal.rows.firstWhere(
    (row) => row.kind == ExclusiveRowKind.clash,
  );
  expect(clash.participantIds.toSet(), {a.participantId, b.participantId});
  expect(clash.pointsByParticipant.values, everyElement(0));
  expect(reveal.unsaidNames, isNotEmpty);
  expect(reveal.nextRoundAt, isNotNull);
  expect(c.battle.scores[c.participantId], 1);
}

void expectThreeExclusives(ExclusiveReveal reveal, List<LiveRoomSeat> seats) {
  final exclusives = reveal.rows.where(
    (row) => row.kind == ExclusiveRowKind.exclusive,
  );
  expect(exclusives, hasLength(3));
  for (final row in exclusives) {
    expect(row.pointsByParticipant.values.single, 2);
  }
}
