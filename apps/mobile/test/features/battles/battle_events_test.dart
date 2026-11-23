import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/data/battle_events.dart';

import 'battle_fixtures.dart';

void main() {
  test('matchmaking:queued has no seq and reads the bot fallback time', () {
    final event = parseBattleServerEvent('matchmaking:queued', {
      'type': 'matchmaking:queued',
      'serverTime': serverTime,
      'data': {
        'ticketId': 't-1',
        'gameType': 'BUZZER',
        'queuedAt': serverTime,
        'botFallbackAt': '2026-11-12T10:00:05.000Z',
      },
    });

    expect(event, isA<MatchmakingQueued>());
    event as MatchmakingQueued;
    expect(event.seq, isNull);
    expect(event.gameType, GameType.buzzer);
    expect(event.botFallbackAt, DateTime.utc(2026, 11, 12, 10, 0, 5));
  });

  test('battle:found reads players, you and the public config', () {
    final event =
        parseBattleServerEvent(
              'battle:found',
              battleEnvelope('battle:found', 1, {
                'gameType': 'BUZZER',
                'mode': 'MATCHMAKING',
                'players': [humanPlayerJson, botPlayerJson],
                'youParticipantId': 'p-human',
                'config': {'roundCount': 5, 'betweenRoundsMs': 3000},
                'readyDeadlineAt': serverTime,
              }),
            )
            as BattleFound;

    expect(event.seq, 1);
    expect(event.battleId, battleId);
    expect(event.isRoomBattle, isFalse);
    expect(event.players.map((player) => player.displayName), [
      'Alice',
      'Bot Karim',
    ]);
    expect(event.players.last.kind, BattlePlayerKind.bot);
    expect(event.publicConfig['roundCount'], 5);
  });

  test('round:start is a reveal round or a grid round by its fields', () {
    final reveal =
        parseBattleServerEvent(
              'round:start',
              battleEnvelope('round:start', 3, {
                'roundNo': 1,
                'gameType': 'CAREER',
                'answerKind': 'PLAYER',
                'stepCount': 6,
              }),
            )
            as RevealRoundStarted;
    final grid =
        parseBattleServerEvent(
              'round:start',
              battleEnvelope('round:start', 3, {
                'roundNo': 1,
                'gameType': 'GRID',
                'rows': [
                  for (final name in ['A', 'B', 'C'])
                    {
                      'kind': 'CLUB',
                      'entity': {'entityId': 'c-$name', 'name': name},
                    },
                ],
                'cols': [
                  for (final name in ['X', 'Y', 'Z'])
                    {
                      'kind': 'NATIONALITY',
                      'entity': {'entityId': 'n-$name', 'name': name},
                    },
                ],
                'firstTurnParticipantId': 'p-bot',
              }),
            )
            as GridRoundStarted;

    expect(reveal.answerKind.code, 'PLAYER');
    expect(reveal.stepCount, 6);
    expect(grid.cols.first.kind, GridCriterionKind.nationality);
    expect(grid.firstTurnParticipantId, 'p-bot');
  });

  test('round:wrong reads an entity answer, a number, or none', () {
    WrongAnswerGiven parse(Map<String, Object?> extra) =>
        parseBattleServerEvent(
              'round:wrong',
              battleEnvelope('round:wrong', 7, {
                'roundNo': 1,
                'participantId': 'p-bot',
                'timedOut': false,
                ...extra,
              }),
            )
            as WrongAnswerGiven;

    expect(
      parse({
        'answer': {'entityId': 'e-1', 'name': 'Nani'},
      }).answer?.entity?.name,
      'Nani',
    );
    expect(
      parse({
        'answer': {'number': 2010},
      }).answer?.number,
      2010,
    );
    expect(parse({}).answer, isNull);
  });

  test(
    'round:result and battle:completed as the backend sends them: scores, placements, '
    'the question id to report and the leaderboard points',
    () {
      final result =
          parseBattleServerEvent('round:result', recordedRoundResultJson)
              as RoundEnded;
      final completed =
          parseBattleServerEvent(
                'battle:completed',
                recordedBattleCompletedJson,
              )
              as BattleCompleted;

      expect(result.questionId, '01a1cf94-8e06-778b-860a-9db35ec13d0a');
      expect(result.winnerParticipantIds, isEmpty);
      expect(result.reveal['steps'], hasLength(4));
      expect(result.pointsByParticipant.values, [0, 0]);
      expect(completed.endReason, 'COMPLETED');
      expect(completed.yourOutcome, BattleOutcome.loss);
      expect(completed.yourPlacement, 2);
      expect(completed.yourPoints, 0);
      expect(completed.placements.first.score, 20);
      expect(completed.arePointsPending, isFalse);
    },
  );

  test('an abandoned battle has no "you" and no placements', () {
    final completed =
        parseBattleServerEvent(
              'battle:completed',
              battleEnvelope('battle:completed', 9, {
                'endReason': 'ABANDONED',
                'placements': <Object>[],
                'pointsPending': false,
              }),
            )
            as BattleCompleted;

    expect(completed.yourOutcome, isNull);
    expect(completed.yourPoints, isNull);
    expect(completed.placements, isEmpty);
  });

  test('error carries its code; unknown events are tolerated', () {
    final error = parseBattleServerEvent('error', {
      'type': 'error',
      'serverTime': serverTime,
      'data': {'code': 'NO_CONTENT', 'message': 'No battle could be started'},
    });
    final future = parseBattleServerEvent(
      'battle:emote',
      battleEnvelope('battle:emote', 12, {'emote': 'clap'}),
    );

    expect((error as BattleServerError).code, 'NO_CONTENT');
    expect(future, isA<UnknownBattleEvent>());
    expect(future.seq, 12);
  });

  test('a broken event names the event and the field', () {
    expect(
      () => parseBattleServerEvent(
        'round:buzzed',
        battleEnvelope('round:buzzed', 6, {
          'roundNo': 1,
          'participantId': 'p-bot',
        }),
      ),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('round:buzzed.data: "answerDeadlineAt"'),
        ),
      ),
    );
  });

  test(
    'one-two events read the ball, the pass types, the evidence and a miss',
    () {
      final missed =
          parseBattleServerEvent(
                'oneTwo:missed',
                battleEnvelope('oneTwo:missed', 9, {
                  'roundNo': 2,
                  'participantId': 'p-bot',
                  'reason': 'BURNED',
                  'entity': {'entityId': 'godin', 'name': 'Godín'},
                }),
              )
              as OneTwoMissed;
      expect(missed.reason, 'BURNED');
      expect(missed.entity?.entityId, 'godin');

      final offer =
          parseBattleServerEvent(
                'oneTwo:offer',
                battleEnvelope('oneTwo:offer', 3, {
                  'roundNo': 1,
                  'ball': {'entityId': 'ramos', 'name': 'Ramos'},
                  'passerId': 'p-human',
                  'passTypes': ['FACED_IN_FINAL', 'CONCEDED_TO'],
                  'pickDeadlineAt': '2026-11-12T10:00:05.000Z',
                }),
              )
              as OneTwoOffered;
      expect(offer.passTypes, ['FACED_IN_FINAL', 'CONCEDED_TO']);
      expect(offer.ball.name, 'Ramos');

      final started = parseBattleServerEvent(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'ONE_TWO',
          'seed': {'entityId': 'ramos', 'name': 'Ramos'},
          'passerId': 'p-human',
        }),
      );
      expect(started, isA<OneTwoRoundStarted>());
      expect(findGameTypeByCode('ONE_TWO'), GameType.oneTwo);
      expect(convertGameTypeToCode(GameType.oneTwo), 'ONE_TWO');
    },
  );

  test(
    'thread events read the room, progress with and without a question, lockouts and hints',
    () {
      final started =
          parseBattleServerEvent(
                'round:start',
                battleEnvelope('round:start', 2, {
                  'roundNo': 1,
                  'gameType': 'THREAD',
                  'roomCount': 5,
                  'room': {
                    'room': 0,
                    'question': 'Who won the 2014 final?',
                    'jumping': false,
                    'hintAt': '2026-11-12T10:00:20.000Z',
                  },
                  'roundDeadlineAt': '2026-11-12T10:02:30.000Z',
                  'jumpsLeft': 1,
                }),
              )
              as ThreadRoundStarted;
      expect(started.roomCount, 5);
      expect(started.room.question, 'Who won the 2014 final?');
      expect(started.room.hintAt, DateTime.utc(2026, 11, 12, 10, 0, 20));
      expect(findGameTypeByCode('THREAD'), GameType.thread);
      expect(convertGameTypeToCode(GameType.thread), 'THREAD');

      final theirs =
          parseBattleServerEvent(
                'thread:progress',
                battleEnvelope('thread:progress', 3, {
                  'roundNo': 1,
                  'participantId': 'p-bot',
                  'room': 2,
                  'jumped': true,
                }),
              )
              as ThreadProgressed;
      expect(theirs.question, isNull);
      expect(theirs.hasJumped, isTrue);

      final locked =
          parseBattleServerEvent(
                'thread:locked',
                battleEnvelope('thread:locked', 4, {
                  'roundNo': 1,
                  'participantId': 'p-human',
                  'lockedUntil': '2026-11-12T10:00:13.000Z',
                }),
              )
              as ThreadLockedOut;
      expect(locked.entity, isNull);

      final hint =
          parseBattleServerEvent(
                'thread:hint',
                battleEnvelope('thread:hint', 5, {
                  'roundNo': 1,
                  'participantId': 'p-human',
                  'room': 0,
                  'letter': 'R',
                }),
              )
              as ThreadHinted;
      expect(hint.letter, 'R');
    },
  );

  test(
    'bridge events read the board, the question, and a right and a grey line',
    () {
      final started =
          parseBattleServerEvent(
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
                    {'line': 6, 'from': 0, 'to': 3},
                  ],
                  'firstPickerId': 'p-human',
                  'goalsSince': '2012-13',
                }),
              )
              as BridgeRoundStarted;
      expect(started.clubs, hasLength(9));
      expect(started.lines.last.to, 3);
      expect(started.goalsSince, '2012-13');
      expect(findGameTypeByCode('BRIDGE'), GameType.bridge);
      expect(convertGameTypeToCode(GameType.bridge), 'BRIDGE');

      final question =
          parseBattleServerEvent(
                'bridge:question',
                battleEnvelope('bridge:question', 4, {
                  'roundNo': 1,
                  'line': 6,
                  'clubs': [
                    {'entityId': 'club0', 'name': 'Club 0'},
                    {'entityId': 'club3', 'name': 'Club 3'},
                  ],
                  'auto': true,
                  'answerDeadlineAt': '2026-11-12T10:00:12.000Z',
                }),
              )
              as BridgeQuestionAsked;
      expect(question.wasPickedByServer, isTrue);
      expect(question.clubs.last.entityId, 'club3');

      final right =
          parseBattleServerEvent(
                'bridge:drawn',
                battleEnvelope('bridge:drawn', 5, {
                  'roundNo': 1,
                  'line': 6,
                  'participantId': 'p-human',
                  'right': true,
                  'result': 'RIGHT',
                  'scorer': {'entityId': 'kane', 'name': 'Kane'},
                  'evidence': [
                    '2017-18 Premier League',
                    '2019-20 Champions League',
                  ],
                  'squares': [
                    {'square': 0, 'ownerId': 'p-human'},
                  ],
                  'scores': {'p-human': 1},
                }),
              )
              as BridgeLineDrawn;
      expect(right.scorer?.name, 'Kane');
      expect(right.evidence, hasLength(2));
      expect(right.closedSquares.single.ownerId, 'p-human');
      expect(right.scores, {'p-human': 1});

      final grey =
          parseBattleServerEvent(
                'bridge:drawn',
                battleEnvelope('bridge:drawn', 6, {
                  'roundNo': 1,
                  'line': 0,
                  'participantId': 'p-bot',
                  'right': false,
                  'result': 'TIME_UP',
                  'squares': [
                    {'square': 1, 'ownerId': null},
                  ],
                  'scores': <String, Object>{},
                }),
              )
              as BridgeLineDrawn;
      expect(grey.isRight, isFalse);
      expect(grey.scorer, isNull);
      expect(grey.evidence, isEmpty);
      expect(grey.closedSquares.single.ownerId, isNull);
    },
  );

  test(
    'imposter events read the secret (never the imposter\'s), turns, clues with a missed turn, the vote and the reveal',
    () {
      expect(findGameTypeByCode('IMPOSTER'), GameType.imposter);
      expect(convertGameTypeToCode(GameType.imposter), 'IMPOSTER');

      final started =
          (parseBattleServerEvent(
                'round:start',
                battleEnvelope('round:start', 2, {
                  'roundNo': 1,
                  'gameType': 'IMPOSTER',
                  'order': ['p-human', 'p-bot'],
                  'clueRounds': 2,
                  'maxClueLength': 40,
                  'isImposter': false,
                  'secret': {'entityId': 'e-messi', 'name': 'Messi'},
                }),
              )
              as ImposterRoundStarted);
      expect(started.order, ['p-human', 'p-bot']);
      expect(started.isImposter, isFalse);
      expect(started.secret?.name, 'Messi');

      final asImposter =
          (parseBattleServerEvent(
                'round:start',
                battleEnvelope('round:start', 2, {
                  'roundNo': 1,
                  'gameType': 'IMPOSTER',
                  'order': ['p-human', 'p-bot'],
                  'clueRounds': 2,
                  'maxClueLength': 40,
                  'isImposter': true,
                }),
              )
              as ImposterRoundStarted);
      expect(asImposter.isImposter, isTrue);
      expect(asImposter.secret, isNull);

      final turn =
          (parseBattleServerEvent(
                'imposter:turn',
                battleEnvelope('imposter:turn', 3, {
                  'roundNo': 1,
                  'participantId': 'p-bot',
                  'clueRound': 2,
                  'clueDeadlineAt': '2026-11-12T10:00:20.000Z',
                }),
              )
              as ImposterTurnStarted);
      expect(turn.turn.participantId, 'p-bot');
      expect(turn.turn.clueRound, 2);
      expect(turn.turn.clueDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 20));

      final clue =
          (parseBattleServerEvent(
                'imposter:clue',
                battleEnvelope('imposter:clue', 4, {
                  'roundNo': 1,
                  'participantId': 'p-human',
                  'clueRound': 1,
                  'text': 'Argentina, number 10',
                }),
              )
              as ImposterClueGiven);
      expect(clue.clue.text, 'Argentina, number 10');
      final missed =
          (parseBattleServerEvent(
                'imposter:clue',
                battleEnvelope('imposter:clue', 5, {
                  'roundNo': 1,
                  'participantId': 'p-bot',
                  'clueRound': 1,
                  'text': null,
                }),
              )
              as ImposterClueGiven);
      expect(missed.clue.text, isNull);

      final open =
          (parseBattleServerEvent(
                'imposter:vote-open',
                battleEnvelope('imposter:vote-open', 6, {
                  'roundNo': 1,
                  'voteDeadlineAt': '2026-11-12T10:01:00.000Z',
                }),
              )
              as ImposterVoteOpened);
      expect(open.voteDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1));
      final voted =
          (parseBattleServerEvent(
                'imposter:voted',
                battleEnvelope('imposter:voted', 7, {
                  'roundNo': 1,
                  'participantId': 'p-human',
                }),
              )
              as ImposterVoted);
      expect(voted.participantId, 'p-human');

      final revealed =
          (parseBattleServerEvent(
                'imposter:revealed',
                battleEnvelope('imposter:revealed', 8, {
                  'roundNo': 1,
                  'imposterId': 'p-bot',
                  'votes': {'p-human': 'p-bot', 'p-bot': null},
                  'caught': true,
                  'guessDeadlineAt': '2026-11-12T10:01:15.000Z',
                }),
              )
              as ImposterRevealed);
      expect(revealed.imposterId, 'p-bot');
      expect(revealed.votes, {'p-human': 'p-bot', 'p-bot': null});
      expect(revealed.isCaught, isTrue);
      expect(revealed.guessDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 15));
    },
  );
}
