import 'dart:async';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/application/battle_session_controller.dart';
import 'package:the_game/features/battles/application/battle_state.dart';
import 'package:the_game/features/battles/data/battle_events.dart';
import 'package:the_game/features/battles/data/battle_socket_connection.dart';
import 'package:the_game/features/battles/data/play_state_repository.dart';
import 'package:the_game/features/rooms/data/battle_room.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/test_overrides.dart';
import 'battle_fixtures.dart';

class FakeBattleSocketConnection implements BattleSocketConnection {
  final _events = StreamController<BattleServerEvent>.broadcast();
  final _statuses = StreamController<BattleSocketStatus>.broadcast();
  final List<(String, Map<String, Object?>)> sentCommands = [];
  int connectCount = 0;

  /// Accepts every command; tests replace it to answer differently.
  BattleCommandResult Function(String event, Map<String, Object?> payload)
  answerCommand = (_, payload) =>
      BattleCommandAccepted({...payload, 'accepted': true});

  @override
  BattleSocketStatus status = BattleSocketStatus.disconnected;

  @override
  Stream<BattleServerEvent> get events => _events.stream;

  @override
  Stream<BattleSocketStatus> get statuses => _statuses.stream;

  @override
  void connect() => connectCount++;

  @override
  void disconnect() => changeStatus(BattleSocketStatus.disconnected);

  @override
  Future<BattleCommandResult> sendCommand(
    String event,
    Map<String, Object?> payload,
  ) async {
    sentCommands.add((event, payload));
    return answerCommand(event, payload);
  }

  @override
  void dispose() {}

  void changeStatus(BattleSocketStatus newStatus) {
    status = newStatus;
    _statuses.add(newStatus);
  }

  void receive(String type, Object? payload) =>
      _events.add(parseBattleServerEvent(type, payload));

  List<String> get sentEventNames => [
    for (final (name, _) in sentCommands) name,
  ];
}

void main() {
  late FakeBattleSocketConnection socket;
  late FakeHttpAdapter adapter;
  final deviceNow = DateTime.utc(2026, 11, 12, 10);

  setUp(() {
    socket = FakeBattleSocketConnection();
    adapter = FakeHttpAdapter((_) => jsonResponse(meJson));
  });

  Future<ProviderContainer> createContainer() async {
    final container = await createSignedInTestContainer(
      adapter,
      extraOverrides: [
        battleSocketConnectionProvider.overrideWithValue(socket),
        deviceClockProvider.overrideWithValue(() => deviceNow),
      ],
    );
    container.listen(battleSessionProvider, (_, _) {});
    return container;
  }

  BattleSessionController controllerOf(ProviderContainer container) =>
      container.read(battleSessionProvider.notifier);

  Map<String, Object?> foundData() => {
    'gameType': 'BUZZER',
    'mode': 'MATCHMAKING',
    'players': [humanPlayerJson, botPlayerJson],
    'youParticipantId': 'p-human',
    'config': {'roundCount': 2},
    'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
  };

  Future<void> receiveBattleFound(ProviderContainer container) async {
    socket.receive(
      'battle:found',
      battleEnvelope('battle:found', 1, foundData()),
    );
    await pumpEventQueue();
  }

  Map<String, Object?> roomJson({
    List<String> memberIds = const ['u-1'],
    String status = 'LOBBY',
  }) => {
    'id': 'r-1',
    'code': 'K7M2QX',
    'status': status,
    'host': {
      'id': 'u-1',
      'displayName': 'Alice',
      'username': null,
      'avatarUrl': null,
    },
    'members': [
      for (final id in memberIds)
        {
          'user': {
            'id': id,
            'displayName': 'Player $id',
            'username': null,
            'avatarUrl': null,
          },
          'joinedAt': serverTime,
        },
    ],
    'maxPlayers': 8,
    'gameType': 'VAULT',
    'segments': [
      {'gameType': 'VAULT', 'roundCount': 3},
      {'gameType': 'BUZZER', 'roundCount': 5},
    ],
    'expiresAt': '2026-11-12T10:15:00.000Z',
    'currentBattleId': null,
    'createdAt': serverTime,
    'topics': <String>[],
    'difficultyLevel': 'MIXED',
  };

  Map<String, Object?> roomEnvelope(
    String type,
    int version,
    Map<String, Object?> data,
  ) => {
    'roomId': 'r-1',
    'version': version,
    'serverTime': serverTime,
    'type': type,
    'data': data,
  };

  test(
    'a room created over REST, then kept up to date by room events; old ones are dropped',
    () async {
      adapter = FakeHttpAdapter(
        (request) => request.path.contains('/battle-rooms')
            ? jsonResponse(roomJson(), status: 201)
            : jsonResponse(meJson),
      );
      final container = await createContainer();
      final controller = controllerOf(container);

      final created = await controller.createRoom(GameType.vault);
      expect(created.code, 'K7M2QX');
      expect(container.read(battleSessionProvider).room?.id, 'r-1');

      socket.receive(
        'room:updated',
        roomEnvelope('room:updated', 3, {
          'room': roomJson(memberIds: ['u-1', 'u-2', 'u-3']),
        }),
      );
      await pumpEventQueue();
      expect(container.read(battleSessionProvider).room?.members, hasLength(3));

      socket.receive(
        'room:updated',
        roomEnvelope('room:updated', 2, {
          'room': roomJson(memberIds: ['u-1', 'u-2']),
        }),
      );
      await pumpEventQueue();
      expect(container.read(battleSessionProvider).room?.members, hasLength(3));

      socket.receive(
        'room:closed',
        roomEnvelope('room:closed', 4, {'roomId': 'r-1', 'reason': 'IDLE'}),
      );
      await pumpEventQueue();
      final session = container.read(battleSessionProvider);
      expect(session.room, isNull);
      expect(session.roomEndReason, 'IDLE');
    },
  );

  test(
    'a room reads its list of games, and the host sends a new one',
    () async {
      adapter = FakeHttpAdapter((request) => jsonResponse(roomJson()));
      final container = await createContainer();
      final controller = controllerOf(container);
      await controller.createRoom(GameType.vault);

      final room = await controller.updateRoom(
        segments: const [
          RoomSegmentChoice(gameType: GameType.vault),
          RoomSegmentChoice(gameType: GameType.buzzer, roundCount: 5),
        ],
      );

      expect(
        room.segments.map((segment) => (segment.gameType, segment.roundCount)),
        [(GameType.vault, 3), (GameType.buzzer, 5)],
      );
      expect(jsonDecode(adapter.sentRequests.last.data as String), {
        'segments': [
          {'gameType': 'VAULT'},
          {'gameType': 'BUZZER', 'roundCount': 5},
        ],
      });
    },
  );

  test(
    'room:resync brings back the room as it is now, and a removal clears it',
    () async {
      adapter = FakeHttpAdapter(
        (request) => request.path.contains('/battle-rooms')
            ? jsonResponse(roomJson())
            : jsonResponse(meJson),
      );
      final container = await createContainer();
      final controller = controllerOf(container);
      await controller.joinRoom('k7m2qx');

      socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {
          'room': roomJson(memberIds: ['u-1', 'u-2'], status: 'IN_BATTLE'),
        },
      });
      await controller.resynchronizeRoom();
      final (event, payload) = socket.sentCommands.last;
      expect(event, 'room:resync');
      expect(payload['roomId'], 'r-1');
      expect(
        container.read(battleSessionProvider).room?.status,
        RoomStatus.inBattle,
      );

      socket.receive(
        'room:removed',
        roomEnvelope('room:removed', 5, {'roomId': 'r-1'}),
      );
      await pumpEventQueue();
      expect(container.read(battleSessionProvider).room, isNull);
      expect(container.read(battleSessionProvider).roomEndReason, 'REMOVED');
    },
  );

  test('the random queue sends matchmaking:join with no game', () async {
    final container = await createContainer();

    await controllerOf(container).joinMatchmaking();

    final (event, payload) = socket.sentCommands.single;
    expect(event, 'matchmaking:join');
    expect(payload.containsKey('gameType'), isFalse);
  });

  test('matchmaking: join, queued, then found', () async {
    final container = await createContainer();

    await controllerOf(container).joinMatchmaking(GameType.buzzer);
    socket.receive('matchmaking:queued', {
      'type': 'matchmaking:queued',
      'serverTime': serverTime,
      'data': {'ticketId': 't-1', 'gameType': 'BUZZER', 'queuedAt': serverTime},
    });
    await pumpEventQueue();
    expect(container.read(battleSessionProvider).isQueued, isTrue);

    await receiveBattleFound(container);

    final (event, payload) = socket.sentCommands.single;
    expect(event, 'matchmaking:join');
    expect(payload['gameType'], 'BUZZER');
    expect(payload['clientMsgId'], isA<String>());
    final session = container.read(battleSessionProvider);
    expect(session.isQueued, isFalse);
    expect(session.battle?.phase, BattlePhase.waitingReady);
  });

  test('battle commands carry the battle id and the current round', () async {
    final container = await createContainer();
    final controller = controllerOf(container);

    expect(
      await controller.buzz(),
      isA<BattleCommandRejected>().having((r) => r.code, 'code', 'NO_ROUND'),
    );

    await receiveBattleFound(container);
    await controller.markReady();
    socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 3,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 4,
      }),
    );
    await pumpEventQueue();
    await controller.buzz();
    await controller.answerWithText('رونالدوو');

    expect(socket.sentEventNames, [
      'battle:ready',
      'round:buzz',
      'round:answer',
    ]);
    final (_, answer) = socket.sentCommands.last;
    expect(answer['battleId'], battleId);
    expect(answer['roundNo'], 3);
    expect(answer['answer'], {'text': 'رونالدوو'});
  });

  test('a grid claim sends the cell and the typed text', () async {
    final container = await createContainer();
    final controller = controllerOf(container);
    Map<String, Object?> criterion(String kind) => {
      'kind': kind,
      'entity': {'entityId': kind, 'name': kind},
    };

    await receiveBattleFound(container);
    socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'GRID',
        'rows': [for (var i = 0; i < 3; i++) criterion('CLUB')],
        'cols': [for (var i = 0; i < 3; i++) criterion('NATIONALITY')],
        'firstTurnParticipantId': 'p-human',
      }),
    );
    await pumpEventQueue();
    await controller.claimGridCell(const GridCell(row: 0, col: 1), 'زيدان');

    final (event, claim) = socket.sentCommands.last;
    expect(event, 'grid:claim');
    expect(claim['roundNo'], 1);
    expect(claim['cell'], {'row': 0, 'col': 1});
    expect(claim['answer'], {'text': 'زيدان'});
  });

  test('auction commands name the current round', () async {
    final container = await createContainer();
    final controller = controllerOf(container);

    await receiveBattleFound(container);
    socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'AUCTION',
        'lists': [
          for (var i = 0; i < 3; i++)
            {'title': 'list $i', 'answerCount': 6 + i},
        ],
        'pickerParticipantId': 'p-human',
        'pickDeadlineAt': '2026-11-12T10:00:10.000Z',
      }),
    );
    await pumpEventQueue();
    await controller.pickAuctionList(2);
    await controller.bidInAuction(5);
    await controller.callAuctionBid();
    await controller.answerInAuction('صلاح');

    final lastFour = socket.sentCommands.reversed.take(4).toList().reversed;
    expect(
      [for (final (event, _) in lastFour) event],
      ['auction:pick', 'auction:bid', 'auction:call', 'auction:answer'],
    );
    final payloads = [for (final (_, payload) in lastFour) payload];
    expect(payloads[0]['list'], 2);
    expect(payloads[1]['amount'], 5);
    expect(payloads[3]['answer'], {'text': 'صلاح'});
    expect(payloads.every((payload) => payload['roundNo'] == 1), isTrue);
  });

  test('hex commands name the current round', () async {
    final container = await createContainer();
    final controller = controllerOf(container);

    await receiveBattleFound(container);
    socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'HEX',
        'size': 3,
        'board': List.filled(9, 'م'),
        'sides': {'p-human': 'WEST_EAST', 'p-bot': 'NORTH_SOUTH'},
        'firstPickerParticipantId': 'p-human',
        'pickDeadlineAt': '2026-11-12T10:00:05.000Z',
        'clearsLeft': {'p-human': 1, 'p-bot': 1},
      }),
    );
    await pumpEventQueue();
    await controller.pickHexCell(4);
    await controller.pickHexCell(2, clear: true);
    await controller.answerInHex('ماني');

    final lastThree = socket.sentCommands.reversed.take(3).toList().reversed;
    expect(
      [for (final (event, _) in lastThree) event],
      ['hex:pick', 'hex:pick', 'hex:answer'],
    );
    final payloads = [for (final (_, payload) in lastThree) payload];
    expect(payloads[0]['cell'], 4);
    expect(payloads[0].containsKey('clear'), isFalse);
    expect(payloads[1]['clear'], isTrue);
    expect(payloads[2]['answer'], {'text': 'ماني'});
    expect(payloads.every((payload) => payload['roundNo'] == 1), isTrue);
  });

  test(
    'a wrong vault try keeps your lockout and try count from the ack',
    () async {
      final container = await createContainer();
      final controller = controllerOf(container);

      await receiveBattleFound(container);
      socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'VAULT',
          'questions': ['q1', 'q2', 'q3', 'q4'],
          'slotCount': 4,
          'roundDeadlineAt': '2026-11-12T10:02:00.000Z',
          'firstLeakAt': '2026-11-12T10:00:45.000Z',
        }),
      );
      await pumpEventQueue();
      socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {
          'opened': false,
          'lockedUntil': '2026-11-12T10:00:13.000Z',
          'tries': 1,
        },
      });
      await controller.tryVaultAnswers([11, 6, 23, 2]);

      final (event, payload) = socket.sentCommands.last;
      expect(event, 'vault:try');
      expect(payload['answers'], [11, 6, 23, 2]);
      expect(payload['roundNo'], 1);
      final round =
          container.read(battleSessionProvider).battle!.currentRound!
              as VaultRound;
      expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 13));
      expect(round.triesByParticipant, {'p-human': 1});
    },
  );

  test(
    'a lineup answer keeps your lockout and your spent accusation from the ack',
    () async {
      final container = await createContainer();
      final controller = controllerOf(container);

      await receiveBattleFound(container);
      socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'LINEUP',
          'title': 'final',
          'slots': [
            for (var index = 0; index < 11; index++)
              {'slot': index, 'line': 'DEF', 'role': null, 'captain': false},
          ],
          'shown': [
            {'entityId': 'p1', 'name': 'One'},
            {'entityId': 'fake', 'name': 'Bench'},
            {'entityId': 'p2', 'name': 'Two'},
          ],
          'roundDeadlineAt': '2026-11-12T10:01:00.000Z',
          'hintsAt': null,
        }),
      );
      await pumpEventQueue();
      socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {'result': 'ACCUSED_WRONG', 'lockedUntil': null},
      });
      await controller.answerInLineup('One');

      final (event, payload) = socket.sentCommands.last;
      expect(event, 'lineup:answer');
      expect(payload['answer'], {'text': 'One'});
      expect(payload['roundNo'], 1);
      var round =
          container.read(battleSessionProvider).battle!.currentRound!
              as LineupRound;
      expect(round.hasUsedYourAccusation, isTrue);
      expect(round.yourLockedUntil, isNull);

      socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {'result': 'WRONG', 'lockedUntil': '2026-11-12T10:00:12.000Z'},
      });
      await controller.answerInLineup('Nobody');
      round =
          container.read(battleSessionProvider).battle!.currentRound!
              as LineupRound;
      expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 12));
    },
  );

  test('one-two passes and answers go out with the round number', () async {
    final container = await createContainer();
    final controller = controllerOf(container);

    await receiveBattleFound(container);
    socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'ONE_TWO',
        'seed': {'entityId': 'ramos', 'name': 'Ramos'},
        'passerId': 'p-human',
      }),
    );
    await pumpEventQueue();
    await controller.passInOneTwo('FACED_IN_FINAL');
    var (event, payload) = socket.sentCommands.last;
    expect(event, 'oneTwo:pass');
    expect(payload['passType'], 'FACED_IN_FINAL');
    expect(payload['roundNo'], 1);

    socket.answerCommand = (_, payload) => BattleCommandAccepted({
      ...payload,
      'accepted': true,
      'data': {'result': 'RETURNED'},
    });
    final result = await controller.answerInOneTwo('Godin');
    (event, payload) = socket.sentCommands.last;
    expect(event, 'oneTwo:answer');
    expect(payload['answer'], {'text': 'Godin'});
    expect(result, isA<BattleCommandAccepted>());
  });

  test(
    'thread answers and jumps go out with the room and the round number',
    () async {
      final container = await createContainer();
      final controller = controllerOf(container);

      await receiveBattleFound(container);
      socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'THREAD',
          'roomCount': 5,
          'room': {'room': 0, 'question': 'Who won?', 'jumping': false},
          'roundDeadlineAt': '2026-11-12T10:02:30.000Z',
          'jumpsLeft': 1,
        }),
      );
      await pumpEventQueue();
      await controller.jumpInThread(0);
      var (event, payload) = socket.sentCommands.last;
      expect(event, 'thread:jump');
      expect(payload['room'], 0);
      expect(payload['roundNo'], 1);

      await controller.answerInThread(0, 'Real Madrid');
      (event, payload) = socket.sentCommands.last;
      expect(event, 'thread:answer');
      expect(payload['answer'], {'text': 'Real Madrid'});
      expect(payload['room'], 0);
    },
  );

  test(
    'imposter clues, votes and guesses go out with the round number',
    () async {
      final container = await createContainer();
      final controller = controllerOf(container);

      await receiveBattleFound(container);
      socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'IMPOSTER',
          'order': ['p-human', 'p-bot'],
          'clueRounds': 1,
          'maxClueLength': 40,
          'isImposter': true,
        }),
      );
      await pumpEventQueue();

      await controller.giveImposterClue('number 10');
      var (event, payload) = socket.sentCommands.last;
      expect(event, 'imposter:clue');
      expect(payload['text'], 'number 10');
      expect(payload['roundNo'], 1);

      await controller.voteForImposter('p-bot');
      (event, payload) = socket.sentCommands.last;
      expect(event, 'imposter:vote');
      expect(payload['participantId'], 'p-bot');

      await controller.guessImposterSecret('Messi');
      (event, payload) = socket.sentCommands.last;
      expect(event, 'imposter:guess');
      expect(payload['answer'], {'text': 'Messi'});
    },
  );

  test(
    'an accepted imposter vote becomes yours at once, a refused one changes nothing',
    () async {
      final container = await createContainer();
      final controller = controllerOf(container);

      await receiveBattleFound(container);
      socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'IMPOSTER',
          'order': ['p-human', 'p-bot', 'p-third'],
          'clueRounds': 1,
          'maxClueLength': 40,
          'isImposter': false,
          'secret': {'entityId': 'q1', 'name': 'Messi'},
        }),
      );
      await pumpEventQueue();
      ImposterRound currentRound() =>
          container.read(battleSessionProvider).battle!.currentRound!
              as ImposterRound;

      await controller.voteForImposter('p-bot');
      expect(currentRound().yourVote, 'p-bot');

      await controller.voteForImposter('p-third');
      expect(currentRound().yourVote, 'p-third');

      socket.answerCommand = (_, _) =>
          const BattleCommandRejected('VOTE_CLOSED');
      await controller.voteForImposter('p-bot');
      expect(currentRound().yourVote, 'p-third');
    },
  );

  test('bridge picks and answers go out with the round number', () async {
    final container = await createContainer();
    final controller = controllerOf(container);

    await receiveBattleFound(container);
    socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'BRIDGE',
        'size': 3,
        'clubs': [
          for (var index = 0; index < 9; index++)
            {'entityId': 'club$index', 'name': 'Club $index'},
        ],
        'lines': [
          {'line': 0, 'from': 0, 'to': 1},
        ],
        'firstPickerId': 'p-human',
        'goalsSince': '2012-13',
      }),
    );
    await pumpEventQueue();
    await controller.pickBridgeLine(0);
    var (event, payload) = socket.sentCommands.last;
    expect(event, 'bridge:pick');
    expect(payload['line'], 0);
    expect(payload['roundNo'], 1);

    socket.answerCommand = (_, payload) => BattleCommandAccepted({
      ...payload,
      'accepted': true,
      'data': {'result': 'RIGHT'},
    });
    final result = await controller.answerOnBridge('Kane');
    (event, payload) = socket.sentCommands.last;
    expect(event, 'bridge:answer');
    expect(payload['answer'], {'text': 'Kane'});
    expect(result, isA<BattleCommandAccepted>());
  });

  test(
    'a mine bury keeps the mines from the ack and counts wrong tries',
    () async {
      final container = await createContainer();
      final controller = controllerOf(container);

      await receiveBattleFound(container);
      socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'MINES',
          'criteria': [
            {
              'kind': 'CLUB',
              'entity': {'entityId': 'arsenal', 'name': 'Arsenal'},
            },
            {
              'kind': 'NATIONALITY',
              'entity': {'entityId': 'france', 'name': 'France'},
            },
          ],
          'answerCount': 25,
          'minesPerPlayer': 3,
          'hearts': 3,
          'buryDeadlineAt': '2026-11-12T10:00:30.000Z',
          'firstTurnParticipantId': 'p-human',
        }),
      );
      await pumpEventQueue();
      socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {
          'mines': [
            {
              'player': {'entityId': 'henry', 'name': 'Thierry Henry'},
              'auto': false,
            },
          ],
          'wrongTriesLeft': 3,
        },
      });
      await controller.buryMine('هنري');

      final (event, payload) = socket.sentCommands.last;
      expect(event, 'mines:bury');
      expect(payload['roundNo'], 1);
      expect(payload['answer'], {'text': 'هنري'});
      MinesRound round() =>
          container.read(battleSessionProvider).battle!.currentRound!
              as MinesRound;
      expect(round().yourMines.single.player.name, 'Thierry Henry');
      expect(round().wrongTriesLeft, 3);

      socket.answerCommand = (_, _) =>
          const BattleCommandRejected('NOT_IN_CATEGORY');
      await controller.buryMine('دروجبا');
      expect(round().wrongTriesLeft, 2);

      await controller.scanForMine('بيريس');
      await controller.answerMines('بيريس');
      expect(socket.sentEventNames.reversed.take(2), [
        'mines:answer',
        'mines:scan',
      ]);
    },
  );

  test(
    'a rock-paper-scissors pick names the current attempt and is remembered',
    () async {
      final container = await createContainer();
      final controller = controllerOf(container);

      expect(
        await controller.pickRockPaperScissors(RockPaperScissorsChoice.rock),
        isA<BattleCommandRejected>(),
      );
      await receiveBattleFound(container);
      socket.receive(
        'battle:rps-start',
        battleEnvelope('battle:rps-start', 2, {
          'attempt': 1,
          'pickDeadlineAt': '2026-11-12T10:00:08.000Z',
        }),
      );
      await pumpEventQueue();
      await controller.pickRockPaperScissors(RockPaperScissorsChoice.paper);

      final (event, payload) = socket.sentCommands.last;
      expect(event, 'battle:rps-pick');
      expect(payload['battleId'], battleId);
      expect(payload['attempt'], 1);
      expect(payload['choice'], 'PAPER');
      expect(
        container.read(battleSessionProvider).battle!.firstMoverDuel!.hasPicked,
        isTrue,
      );
    },
  );

  test('a seq gap sends battle:resync and applies the snapshot', () async {
    final container = await createContainer();
    socket.answerCommand = (event, payload) => event == 'battle:resync'
        ? const BattleCommandAccepted({
            'accepted': true,
            'snapshot': {
              'status': 'IN_PROGRESS',
              'gameType': 'BUZZER',
              'mode': 'MATCHMAKING',
              'players': [humanPlayerJson, botPlayerJson],
              'rounds': <Object>[],
              'scores': [
                {'participantId': 'p-human', 'score': 10},
              ],
              'seq': 7,
            },
          })
        : BattleCommandAccepted({...payload, 'accepted': true});
    await receiveBattleFound(container);

    socket.receive(
      'round:clue',
      battleEnvelope('round:clue', 5, {'roundNo': 1, 'index': 2, 'clue': 'x'}),
    );
    await pumpEventQueue();

    final (event, payload) = socket.sentCommands.single;
    expect(event, 'battle:resync');
    expect(payload['lastSeq'], 1);
    final battle = container.read(battleSessionProvider).battle!;
    expect(battle.needsResync, isFalse);
    expect(battle.lastSeq, 7);
    expect(battle.scores['p-human'], 10);
  });

  test('a resync refused with NOT_PARTICIPANT ends the battle', () async {
    final container = await createContainer();
    socket.answerCommand = (event, payload) => event == 'battle:resync'
        ? const BattleCommandRejected('NOT_PARTICIPANT')
        : BattleCommandAccepted({...payload, 'accepted': true});
    await receiveBattleFound(container);

    socket.receive(
      'round:clue',
      battleEnvelope('round:clue', 5, {'roundNo': 1, 'index': 2, 'clue': 'x'}),
    );
    await pumpEventQueue();

    final battle = container.read(battleSessionProvider).battle!;
    expect(battle.phase, BattlePhase.endedWhileAway);
    expect(battle.isFinished, isTrue);
    expect(battle.needsResync, isFalse);
    expect(battle.currentRound, isNull);
  });

  test('a resync refused for another reason keeps the battle', () async {
    final container = await createContainer();
    socket.answerCommand = (event, payload) => event == 'battle:resync'
        ? const BattleCommandRejected(BattleCommandRejected.noAck)
        : BattleCommandAccepted({...payload, 'accepted': true});
    await receiveBattleFound(container);

    await controllerOf(container).resynchronizeBattle();

    expect(
      container.read(battleSessionProvider).battle?.phase,
      BattlePhase.waitingReady,
    );
  });

  test(
    'connecting synchronizes the clock and resyncs a running battle',
    () async {
      final container = await createContainer();
      socket.answerCommand = (event, payload) => event == 'time:sync'
          ? BattleCommandAccepted({
              't0': payload['t0'],
              'serverTime': deviceNow
                  .add(const Duration(seconds: 2))
                  .toIso8601String(),
            })
          : const BattleCommandRejected('NOT_PARTICIPANT');
      await receiveBattleFound(container);

      socket.changeStatus(BattleSocketStatus.connected);
      await pumpEventQueue();

      final session = container.read(battleSessionProvider);
      expect(session.connection, BattleSocketStatus.connected);
      expect(socket.sentEventNames, [
        ...List.filled(5, 'time:sync'),
        'battle:resync',
      ]);
      expect(session.clock.offset, const Duration(seconds: 2));
    },
  );

  test('a refused handshake refreshes the token once, then reconnects', () async {
    final container = await createContainer();
    controllerOf(container).connect();

    socket.changeStatus(BattleSocketStatus.refused);
    await pumpEventQueue();
    socket.changeStatus(BattleSocketStatus.connecting);
    socket.changeStatus(BattleSocketStatus.refused);
    await pumpEventQueue();

    // One REST call lets the auth interceptor refresh; no second loop after another refusal.
    expect(adapter.sentRequests.map((request) => request.path), ['/v1/me']);
    expect(
      adapter.sentRequests.single.headers['Authorization'],
      'Bearer test-access-token',
    );
    expect(socket.connectCount, 2);
  });

  test('NO_CONTENT clears the queue and is kept for the screen', () async {
    final container = await createContainer();
    socket.receive('matchmaking:queued', {
      'type': 'matchmaking:queued',
      'serverTime': serverTime,
      'data': {'ticketId': 't-1', 'queuedAt': serverTime},
    });
    socket.receive('error', {
      'type': 'error',
      'serverTime': serverTime,
      'data': {'code': 'NO_CONTENT', 'message': 'No battle could be started'},
    });
    await pumpEventQueue();

    final session = container.read(battleSessionProvider);
    expect(session.isQueued, isFalse);
    expect(session.lastServerError?.code, 'NO_CONTENT');
  });

  test('a finished battle is dismissed only once it is finished', () async {
    final container = await createContainer();
    await receiveBattleFound(container);
    final controller = controllerOf(container)..dismissFinishedBattle();
    expect(container.read(battleSessionProvider).battle, isNotNull);

    socket.receive(
      'battle:cancelled',
      battleEnvelope('battle:cancelled', 2, {'reason': 'READY_TIMEOUT'}),
    );
    await pumpEventQueue();
    controller.dismissFinishedBattle();

    expect(container.read(battleSessionProvider).battle, isNull);
  });

  group('resuming after a restart (play-state)', () {
    Map<String, Object?> playStateJson({Object? queue, Object? battle}) => {
      'queue': queue,
      'room': null,
      'battle': battle,
      'serverTime': serverTime,
    };

    test('a queued ticket is restored', () async {
      adapter = FakeHttpAdapter(
        (_) => jsonResponse(
          playStateJson(
            queue: {
              'ticketId': 't-9',
              'gameType': 'CAREER',
              'status': 'QUEUED',
              'queuedAt': serverTime,
              'botFallbackAt': null,
            },
          ),
        ),
      );
      final container = await createContainer();

      final playState = await controllerOf(container).resumePlayState();

      expect(playState.isIdle, isFalse);
      final ticket = container.read(battleSessionProvider).queuedTicket;
      expect(ticket?.ticketId, 't-9');
      expect(ticket?.gameType, GameType.career);
    });

    test(
      'a running battle is rebuilt from a snapshot, with the seat found',
      () async {
        adapter = FakeHttpAdapter(
          (request) => request.path == '/v1/me/play-state'
              ? jsonResponse(
                  playStateJson(
                    battle: {'battleId': battleId, 'status': 'IN_PROGRESS'},
                  ),
                )
              : jsonResponse({...meJson, 'id': 'u-1'}),
        );
        socket.answerCommand = (event, payload) => const BattleCommandAccepted({
          'accepted': true,
          'snapshot': {
            'status': 'IN_PROGRESS',
            'gameType': 'BUZZER',
            'mode': 'MATCHMAKING',
            'players': [humanPlayerJson, botPlayerJson],
            'rounds': <Object>[],
            'scores': <Object>[],
            'seq': 12,
          },
        });
        final container = await createContainer();

        await controllerOf(container).resumePlayState();

        final (event, payload) = socket.sentCommands.single;
        expect(event, 'battle:resync');
        expect(payload['battleId'], battleId);
        final battle = container.read(battleSessionProvider).battle!;
        expect(battle.youParticipantId, 'p-human');
        expect(battle.gameType, GameType.buzzer);
        expect(battle.lastSeq, 12);
        expect(battle.needsResync, isFalse);
      },
    );

    test('REST matchmaking with no game joins the random queue', () async {
      adapter = FakeHttpAdapter(
        (request) => jsonResponse({
          'ticketId': 't-2',
          'gameType': null,
          'status': 'QUEUED',
          'queuedAt': serverTime,
          'botFallbackAt': null,
        }, status: 201),
      );
      final container = await createContainer();

      final ticket = await container
          .read(playStateRepositoryProvider)
          .joinMatchmaking();

      expect(jsonDecode(adapter.sentRequests.single.data as String), isEmpty);
      expect(ticket.gameType, isNull);
    });

    test('REST matchmaking sends the game type and reads the ticket', () async {
      adapter = FakeHttpAdapter(
        (request) => request.method == 'POST'
            ? jsonResponse({
                'ticketId': 't-1',
                'gameType': 'BUZZER',
                'status': 'QUEUED',
                'queuedAt': serverTime,
                'botFallbackAt': '2026-11-12T10:00:05.000Z',
              }, status: 201)
            : jsonResponse(null, status: 204),
      );
      final container = await createContainer();
      final repository = container.read(playStateRepositoryProvider);

      final ticket = await repository.joinMatchmaking(GameType.buzzer);
      await repository.leaveMatchmaking();

      expect(jsonDecode(adapter.sentRequests.first.data as String), {
        'gameType': 'BUZZER',
      });
      expect(ticket.botFallbackAt, DateTime.utc(2026, 11, 12, 10, 0, 5));
      expect(adapter.sentRequests.map((r) => '${r.method} ${r.path}'), [
        'POST /v1/battles/matchmaking',
        'DELETE /v1/battles/matchmaking',
      ]);
    });
  });
}
