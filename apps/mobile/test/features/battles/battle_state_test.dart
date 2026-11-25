import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/application/battle_state.dart';
import 'package:the_game/features/battles/data/battle_events.dart';

import 'battle_fixtures.dart';

BattleServerEvent event(String type, int seq, Map<String, Object?> data) =>
    parseBattleServerEvent(type, battleEnvelope(type, seq, data));

BattleState foundBattle() => createBattleStateFromFound(
  event('battle:found', 1, {
        'gameType': 'BUZZER',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'youParticipantId': 'p-human',
        'config': {'roundCount': 2},
        'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
      })
      as BattleFound,
);

BattleState applyAll(BattleState state, List<BattleServerEvent> events) =>
    events.fold(state, applyBattleEvent);

void main() {
  group('a battle of several games (08 §19)', () {
    BattleState segmentedBattle() => createBattleStateFromFound(
      event('battle:found', 1, {
            'gameType': 'BUZZER',
            'segments': [
              {'segmentNo': 1, 'gameType': 'BUZZER', 'roundCount': 1},
              {'segmentNo': 2, 'gameType': 'GRID', 'roundCount': 1},
            ],
            'mode': 'MATCHMAKING',
            'players': [humanPlayerJson, botPlayerJson],
            'youParticipantId': 'p-human',
            'config': {'roundCount': 1},
            'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
          })
          as BattleFound,
    );
    Map<String, Object?> line(String id, int points, int place, int pp) => {
      'participantId': id,
      'points': points,
      'place': place,
      'placePoints': pp,
    };

    test(
      'switches game and rules at segment:start and keeps each segment\'s places',
      () {
        final state = applyAll(segmentedBattle(), [
          event('battle:started', 2, {
            'startedAt': '2026-11-12T10:00:03.000Z',
            'players': [humanPlayerJson, botPlayerJson],
          }),
          event('segment:start', 3, {
            'segmentNo': 1,
            'gameType': 'BUZZER',
            'roundCount': 1,
            'firstRoundNo': 1,
            'config': {'roundCount': 1},
          }),
          event('round:start', 4, {
            'roundNo': 1,
            'gameType': 'BUZZER',
            'answerKind': 'PLAYER',
            'stepCount': 3,
            'segmentNo': 1,
          }),
          event('segment:end', 5, {
            'segmentNo': 1,
            'results': [line('p-human', 3, 1, 1), line('p-bot', 0, 2, 0)],
          }),
          event('segment:start', 6, {
            'segmentNo': 2,
            'gameType': 'GRID',
            'roundCount': 1,
            'firstRoundNo': 2,
            'config': {'roundCount': 1, 'turnMs': 1000},
          }),
        ]);

        expect(state.segments.map((segment) => segment.gameType), [
          GameType.buzzer,
          GameType.grid,
        ]);
        expect(state.gameType, GameType.grid);
        expect(state.currentSegmentNo, 2);
        expect(
          state.currentRound,
          isNull,
          reason: 'the last Buzzer round is not shown as the Grid game starts',
        );
        expect(state.publicConfig['turnMs'], 1000);
        expect(state.segments.first.results?.first.placePoints, 1);
        expect(state.segments.last.results, isNull);
        expect(state.placePointsOf('p-human'), 1);
        expect(state.placePointsOf('p-bot'), 0);
      },
    );

    test(
      'a snapshot brings back the segments, their results and the current one',
      () {
        final state = applyBattleSnapshot(segmentedBattle(), {
          'status': 'IN_PROGRESS',
          'gameType': 'GRID',
          'segmentNo': 2,
          'segments': [
            {
              'segmentNo': 1,
              'gameType': 'BUZZER',
              'roundCount': 1,
              'results': [line('p-human', 0, 2, 0), line('p-bot', 2, 1, 1)],
            },
            {'segmentNo': 2, 'gameType': 'GRID', 'roundCount': 1},
          ],
          'config': {'roundCount': 1, 'turnMs': 1000},
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'rounds': <Object>[],
          'scores': [
            {'participantId': 'p-human', 'score': 0},
            {'participantId': 'p-bot', 'score': 2},
          ],
          'seq': 9,
        });

        expect(state.gameType, GameType.grid);
        expect(state.currentSegmentNo, 2);
        expect(state.publicConfig['turnMs'], 1000);
        expect(state.placePointsOf('p-bot'), 1);
      },
    );
  });

  test('a reveal round: clues, a wrong buzz, a resume, a result', () {
    final state = applyAll(foundBattle(), [
      event('battle:started', 2, {
        'startedAt': '2026-11-12T10:00:03.000Z',
        'players': [humanPlayerJson, botPlayerJson],
      }),
      event('round:start', 3, {
        'roundNo': 1,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 3,
      }),
      event('round:clue', 4, {
        'roundNo': 1,
        'index': 1,
        'clue': 'first',
        'nextClueAt': '2026-11-12T10:00:08.000Z',
      }),
      event('round:buzzed', 5, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'answerDeadlineAt': '2026-11-12T10:00:12.000Z',
      }),
    ]);

    final buzzed = state.currentRound! as RevealRound;
    expect(state.phase, BattlePhase.inProgress);
    expect(buzzed.answerKind?.code, 'PLAYER');
    expect(buzzed.revealedClues, ['first']);
    expect(buzzed.buzzHolderParticipantId, 'p-bot');
    expect(buzzed.nextClueAt, isNull, reason: 'the reveal pauses on a buzz');

    final afterWrong = applyAll(state, [
      event('round:wrong', 6, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'timedOut': true,
      }),
      event('round:resumed', 7, {
        'roundNo': 1,
        'nextClueAt': '2026-11-12T10:00:15.000Z',
      }),
    ]);
    final resumed = afterWrong.currentRound! as RevealRound;
    expect(resumed.buzzHolderParticipantId, isNull);
    expect(resumed.lockedOutParticipantIds, {'p-bot'});
    expect(resumed.nextClueAt, DateTime.utc(2026, 11, 12, 10, 0, 15));

    final ended = applyBattleEvent(
      afterWrong,
      event('round:result', 8, {
        'roundNo': 1,
        'questionId': 'q-1',
        'winnerParticipantIds': ['p-human'],
        'reveal': <String, Object?>{},
        'points': [
          {'participantId': 'p-human', 'points': 10},
        ],
        'scores': [
          {'participantId': 'p-human', 'score': 10},
          {'participantId': 'p-bot', 'score': 0},
        ],
      }),
    );
    expect(ended.currentRound, isNull);
    expect(ended.scores, {'p-human': 10, 'p-bot': 0});
    expect(ended.finishedRounds.single.winnerParticipantIds, ['p-human']);
    expect(ended.finishedRounds.single.questionId, 'q-1');
    expect(ended.lastSeq, 8);
  });

  test('a repeated seq is ignored', () {
    final started = event('battle:started', 2, {
      'startedAt': '2026-11-12T10:00:03.000Z',
      'players': [humanPlayerJson, botPlayerJson],
    });
    final clue = event('round:start', 3, {
      'roundNo': 1,
      'gameType': 'BUZZER',
      'answerKind': 'PLAYER',
      'stepCount': 3,
    });

    final state = applyAll(foundBattle(), [started, clue, clue, started]);

    expect(state.lastSeq, 3);
    expect(state.needsResync, isFalse);
  });

  test('a gap asks for a resync and ignores events until the snapshot', () {
    final state = applyAll(foundBattle(), [
      event('round:start', 3, {
        'roundNo': 1,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 3,
      }),
      event('battle:started', 2, {
        'startedAt': '2026-11-12T10:00:03.000Z',
        'players': [humanPlayerJson, botPlayerJson],
      }),
    ]);

    expect(state.needsResync, isTrue);
    expect(state.lastSeq, 1);
    expect(state.phase, BattlePhase.waitingReady);
  });

  test('a snapshot replaces the live state and clears the resync flag', () {
    final waiting = applyBattleEvent(
      foundBattle(),
      event('round:clue', 9, {'roundNo': 1, 'index': 2, 'clue': 'x'}),
    );
    expect(waiting.needsResync, isTrue);

    final state = applyBattleSnapshot(waiting, {
      'status': 'IN_PROGRESS',
      'gameType': 'BUZZER',
      'mode': 'MATCHMAKING',
      'players': [humanPlayerJson, botPlayerJson],
      'currentRound': {
        'roundNo': 1,
        'phase': 'REVEALING',
        'stepCount': 3,
        'revealedClues': ['first', 'second'],
        'buzzHolder': null,
        'lockedOut': ['p-bot'],
        'deadlines': {
          'answerDeadlineAt': null,
          'nextClueAt': '2026-11-12T10:00:20.000Z',
        },
      },
      'rounds': <Object>[],
      'scores': [
        {'participantId': 'p-human', 'score': 0},
        {'participantId': 'p-bot', 'score': 0},
      ],
      'seq': 9,
    });

    final round = state.currentRound! as RevealRound;
    expect(state.needsResync, isFalse);
    expect(state.lastSeq, 9);
    expect(state.phase, BattlePhase.inProgress);
    expect(round.revealedClues, ['first', 'second']);
    expect(round.lockedOutParticipantIds, {'p-bot'});
    expect(round.answerKind, isNull, reason: 'a snapshot has no answer kind');

    // Events continue right after the snapshot's seq.
    final next = applyBattleEvent(
      state,
      event('round:clue', 10, {'roundNo': 1, 'index': 3, 'clue': 'third'}),
    );
    expect((next.currentRound! as RevealRound).revealedClues, hasLength(3));
  });

  group('an auction round', () {
    final lists = [
      {'title': 'هدافو ليفربول في دوري أبطال أوروبا 2018-19', 'answerCount': 9},
      {
        'title': 'هدافو ريال مدريد في دوري أبطال أوروبا 2016-17',
        'answerCount': 12,
      },
      {
        'title': 'صانعو أهداف ليفربول في الدوري الإنجليزي الممتاز 2019-20',
        'answerCount': 15,
      },
    ];
    Map<String, Object?> salah() => {'entityId': 'salah', 'name': 'محمد صلاح'};

    BattleState playAuctionRound() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'AUCTION',
        'lists': lists,
        'pickerParticipantId': 'p-bot',
        'pickDeadlineAt': '2026-11-12T10:00:10.000Z',
      }),
      event('auction:picked', 3, {
        'roundNo': 1,
        'list': 0,
        'title': lists[0]['title'],
        'answerCount': 9,
        'auto': false,
      }),
      event('auction:turn', 4, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'currentBid': null,
        'currentBidderId': null,
        'turnDeadlineAt': '2026-11-12T10:00:18.000Z',
      }),
      event('auction:bid', 5, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'amount': 4,
        'allIn': false,
      }),
      event('auction:turn', 6, {
        'roundNo': 1,
        'participantId': 'p-human',
        'currentBid': 4,
        'currentBidderId': 'p-bot',
        'turnDeadlineAt': '2026-11-12T10:00:26.000Z',
      }),
      event('auction:bid', 7, {
        'roundNo': 1,
        'participantId': 'p-human',
        'amount': 7,
        'allIn': false,
      }),
      event('auction:proof', 8, {
        'roundNo': 1,
        'proverParticipantId': 'p-human',
        'amount': 7,
        'maxWrong': 3,
        'proofDeadlineAt': '2026-11-12T10:01:11.000Z',
        'reason': 'CALL',
      }),
      event('auction:answered', 9, {
        'roundNo': 1,
        'participantId': 'p-human',
        'phase': 'PROOF',
        'outcome': 'CORRECT',
        'player': salah(),
        'found': 1,
        'strikes': 0,
      }),
      event('auction:answered', 10, {
        'roundNo': 1,
        'participantId': 'p-human',
        'phase': 'PROOF',
        'outcome': 'REPEATED',
        'player': salah(),
        'found': 1,
        'strikes': 1,
      }),
    ]);

    test(
      'pick, bids, a call, then the proof with a right and a repeated name',
      () {
        final round = playAuctionRound().currentRound! as AuctionRound;
        expect(round.lists.map((list) => list.answerCount), [9, 12, 15]);
        expect(round.phase, AuctionPhase.proving);
        expect(round.pickedList, 0);
        expect(round.currentBid, 7);
        expect(round.proverParticipantId, 'p-human');
        expect(round.maxWrong, 3);
        expect(round.saidNames.single.player.name, 'محمد صلاح');
        expect(round.strikes, 1);
        expect(round.lastAnswer!.outcome, AuctionAnswerOutcome.repeated);
        expect(round.deadline, DateTime.utc(2026, 11, 12, 10, 1, 11));
      },
    );

    test('a bust opens the steal for the other player', () {
      final state = applyAll(playAuctionRound(), [
        event('auction:steal', 11, {
          'roundNo': 1,
          'stealerParticipantId': 'p-bot',
          'names': 1,
          'stealDeadlineAt': '2026-11-12T10:01:30.000Z',
        }),
      ]);
      final round = state.currentRound! as AuctionRound;
      expect(round.phase, AuctionPhase.stealing);
      expect(round.stealerParticipantId, 'p-bot');
    });

    test('a snapshot restores the bidding and the names said', () {
      final restored = applyBattleSnapshot(playAuctionRound(), {
        'status': 'IN_PROGRESS',
        'gameType': 'AUCTION',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'currentRound': {
          'roundNo': 1,
          'lists': lists,
          'phase': 'PROVING',
          'picker': 'p-bot',
          'pickedList': 0,
          'bids': [
            {'participantId': 'p-bot', 'amount': 4},
            {'participantId': 'p-human', 'amount': 9},
          ],
          'turnOf': null,
          'prover': 'p-human',
          'amount': 9,
          'allIn': true,
          'maxWrong': 1,
          'found': [
            {'player': salah(), 'saidBy': 'p-human'},
          ],
          'strikes': 0,
          'stealer': null,
          'deadlines': {'proofDeadlineAt': '2026-11-12T10:01:11.000Z'},
        },
        'rounds': <Object>[],
        'scores': <Object>[],
        'seq': 12,
      });
      final round = restored.currentRound! as AuctionRound;
      expect(round.phase, AuctionPhase.proving);
      expect(round.isAllIn, isTrue);
      expect(round.currentBid, 9);
      expect(round.saidNames.single.participantId, 'p-human');
      expect(round.deadline, DateTime.utc(2026, 11, 12, 10, 1, 11));
    });
  });

  group('a hex board', () {
    Map<String, Object?> mane() => {'entityId': 'mane', 'name': 'ساديو ماني'};

    BattleState playHexBoard() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'HEX',
        'size': 3,
        'board': ['م', 'ب', 'ك', 'ا', 'د', 'ج', 'ف', 'ر', 'ل'],
        'sides': {'p-human': 'WEST_EAST', 'p-bot': 'NORTH_SOUTH'},
        'firstPickerParticipantId': 'p-human',
        'pickDeadlineAt': '2026-11-12T10:00:05.000Z',
        'clearsLeft': {'p-human': 1, 'p-bot': 1},
      }),
      event('hex:race', 3, {
        'roundNo': 1,
        'cell': 0,
        'pickedBy': 'p-human',
        'auto': false,
        'cleared': false,
        'question': 'هدافو ليفربول في دوري أبطال أوروبا 2018-19',
        'letter': 'م',
        'answerDeadlineAt': '2026-11-12T10:00:20.000Z',
      }),
      event('hex:answered', 4, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'lockedUntil': '2026-11-12T10:00:09.000Z',
      }),
      event('hex:claimed', 5, {
        'roundNo': 1,
        'cell': 0,
        'participantId': 'p-human',
        'player': mane(),
        'rightNames': [
          {'entityId': 'milner', 'name': 'جيمس ميلنر'},
        ],
      }),
      event('hex:turn', 6, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'pickDeadlineAt': '2026-11-12T10:00:13.000Z',
      }),
    ]);

    test('a race, a lockout, a claimed cell, then the other player picks', () {
      final round = playHexBoard().currentRound! as HexRound;
      expect(round.board, hasLength(9));
      expect(round.sides['p-human'], HexSide.westEast);
      expect(round.owners[0], 'p-human');
      expect(round.phase, HexPhase.picking);
      expect(round.turnParticipantId, 'p-bot');
      expect(round.racingCell, isNull);
      expect(round.lastRightNames.single.name, 'جيمس ميلنر');
    });

    test('a cleared cell goes back to open and the clear is used up', () {
      final state = applyAll(playHexBoard(), [
        event('hex:race', 7, {
          'roundNo': 1,
          'cell': 0,
          'pickedBy': 'p-bot',
          'auto': false,
          'cleared': true,
          'question': 'هدافو ريال مدريد في دوري أبطال أوروبا 2016-17',
          'letter': 'م',
          'answerDeadlineAt': '2026-11-12T10:00:28.000Z',
        }),
      ]);
      final round = state.currentRound! as HexRound;
      expect(round.owners[0], isNull);
      expect(round.clearsLeft, {'p-human': 1, 'p-bot': 0});
      expect(round.phase, HexPhase.racing);
      expect(round.letter, 'م');
    });

    test('a snapshot restores owners, the race and lockouts', () {
      final restored = applyBattleSnapshot(playHexBoard(), {
        'status': 'IN_PROGRESS',
        'gameType': 'HEX',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'currentRound': {
          'roundNo': 1,
          'size': 3,
          'board': ['م', 'ب', 'ك', 'ا', 'د', 'ج', 'ف', 'ر', 'ل'],
          'owners': [
            'p-human',
            null,
            null,
            null,
            'p-bot',
            null,
            null,
            null,
            null,
          ],
          'sides': {'p-human': 'WEST_EAST', 'p-bot': 'NORTH_SOUTH'},
          'phase': 'RACING',
          'turnOf': 'p-bot',
          'racingCell': 1,
          'question': 'هدافو برشلونة في الدوري الإسباني 2014-15',
          'letter': 'ب',
          'lockedUntil': {'p-human': '2026-11-12T10:00:31.000Z', 'p-bot': null},
          'clearsLeft': {'p-human': 1, 'p-bot': 1},
          'picks': 3,
          'deadline': '2026-11-12T10:00:40.000Z',
        },
        'rounds': <Object>[],
        'scores': <Object>[],
        'seq': 9,
      });
      final round = restored.currentRound! as HexRound;
      expect(round.owners[4], 'p-bot');
      expect(round.racingCell, 1);
      expect(round.letter, 'ب');
      expect(round.lockedUntil, {
        'p-human': DateTime.utc(2026, 11, 12, 10, 0, 31),
      });
    });
  });

  group('a lineup round', () {
    Map<String, Object?> slot(int index, String line, {bool captain = false}) =>
        {'slot': index, 'line': line, 'role': null, 'captain': captain};
    final slots = [
      slot(0, 'GK'),
      for (var index = 1; index <= 4; index++) slot(index, 'DEF'),
      slot(5, 'MID', captain: true),
      for (var index = 6; index <= 7; index++) slot(index, 'MID'),
      for (var index = 8; index <= 10; index++) slot(index, 'FWD'),
    ];
    final shown = [
      {'entityId': 'p1', 'name': 'لاعب ١'},
      {'entityId': 'fake', 'name': 'البديل'},
      {'entityId': 'p2', 'name': 'لاعب ٢'},
    ];
    BattleState playLineupRound() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'LINEUP',
        'title': 'ليفربول أمام توتنهام، النهائي',
        'slots': slots,
        'shown': shown,
        'roundDeadlineAt': '2026-11-12T10:01:00.000Z',
        'hintsAt': '2026-11-12T10:00:30.000Z',
      }),
      event('lineup:placed', 3, {
        'roundNo': 1,
        'slot': 5,
        'player': {'entityId': 'p5', 'name': 'القائد'},
        'participantId': 'p-bot',
      }),
      event('lineup:hint', 4, {
        'roundNo': 1,
        'letters': [
          {'slot': 0, 'letter': 'أ'},
          {'slot': 3, 'letter': 'م'},
        ],
      }),
    ]);

    test('the formation, the shown names, a placed captain and the hints', () {
      final round = playLineupRound().currentRound! as LineupRound;
      expect(round.title, contains('النهائي'));
      expect(round.slots, hasLength(11));
      expect(round.slots[5].spec.isCaptain, isTrue);
      expect(round.slots[5].placed?.name, 'القائد');
      expect(round.slots[5].placedBy, 'p-bot');
      expect(round.shown.map((name) => name.entityId), ['p1', 'fake', 'p2']);
      expect(round.letters, {0: 'أ', 3: 'م'});
      expect(round.hasUsedYourAccusation, isFalse);
    });

    test(
      'a placed name drops its hint; unmasking the fake places the real shown names for nobody',
      () {
        final state = applyAll(playLineupRound(), [
          event('lineup:placed', 5, {
            'roundNo': 1,
            'slot': 3,
            'player': {'entityId': 'p3', 'name': 'مدافع'},
            'participantId': 'p-human',
          }),
          event('lineup:accused', 6, {
            'roundNo': 1,
            'participantId': 'p-human',
            'right': true,
            'player': {'entityId': 'fake', 'name': 'البديل'},
          }),
          event('lineup:placed', 7, {
            'roundNo': 1,
            'slot': 1,
            'player': {'entityId': 'p1', 'name': 'لاعب ١'},
            'participantId': null,
          }),
        ]);
        final round = state.currentRound! as LineupRound;
        expect(round.letters, {0: 'أ'});
        expect(round.fake?.entityId, 'fake');
        expect(round.fakeUnmaskedBy, 'p-human');
        expect(round.hasUsedYourAccusation, isTrue);
        expect(round.slots[1].placed?.entityId, 'p1');
        expect(round.slots[1].placedBy, isNull);
      },
    );

    test(
      "the opponent's wrong accusation names nobody and leaves your accusation",
      () {
        final state = applyAll(playLineupRound(), [
          event('lineup:accused', 5, {
            'roundNo': 1,
            'participantId': 'p-bot',
            'right': false,
          }),
        ]);
        final round = state.currentRound! as LineupRound;
        expect(round.fake, isNull);
        expect(round.hasUsedYourAccusation, isFalse);
      },
    );

    test(
      'a snapshot restores placed names, hints, the fake and your own state',
      () {
        final restored = applyBattleSnapshot(playLineupRound(), {
          'status': 'IN_PROGRESS',
          'gameType': 'LINEUP',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 1,
            'title': 'ليفربول أمام توتنهام، النهائي',
            'slots': [
              for (final entry in slots)
                {
                  ...entry,
                  'placed': entry['slot'] == 5
                      ? {
                          'player': {'entityId': 'p5', 'name': 'القائد'},
                          'participantId': 'p-bot',
                        }
                      : null,
                },
            ],
            'shown': shown,
            'fake': {
              'player': {'entityId': 'fake', 'name': 'البديل'},
              'unmaskedBy': 'p-bot',
            },
            'hints': [
              {'slot': 0, 'letter': 'أ'},
            ],
            'lockedUntil': '2026-11-12T10:00:20.000Z',
            'accusationUsed': true,
            'points': {'p-bot': 5},
            'roundDeadlineAt': '2026-11-12T10:01:00.000Z',
            'hintsAt': null,
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 8,
        });
        final round = restored.currentRound! as LineupRound;
        expect(round.slots[5].placed?.name, 'القائد');
        expect(round.slots[0].placed, isNull);
        expect(round.fakeUnmaskedBy, 'p-bot');
        expect(round.letters, {0: 'أ'});
        expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 20));
        expect(round.hasUsedYourAccusation, isTrue);
      },
    );
  });

  group('a one-two rally', () {
    const seed = {'entityId': 'ramos', 'name': 'راموس'};
    const godin = {'entityId': 'godin', 'name': 'جودين'};
    BattleState playOneTwoRally() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'ONE_TWO',
        'seed': seed,
        'passerId': 'p-bot',
      }),
      event('oneTwo:offer', 3, {
        'roundNo': 1,
        'ball': seed,
        'passerId': 'p-bot',
        'passTypes': ['FACED_IN_FINAL', 'SCORED_IN_SAME_MATCH'],
        'pickDeadlineAt': '2026-11-12T10:00:05.000Z',
      }),
      event('oneTwo:passed', 4, {
        'roundNo': 1,
        'passType': 'SCORED_IN_SAME_MATCH',
        'receiverId': 'p-human',
        'answerDeadlineAt': '2026-11-12T10:00:15.000Z',
        'random': false,
      }),
      event('oneTwo:returned', 5, {
        'roundNo': 1,
        'entity': godin,
        'passType': 'SCORED_IN_SAME_MATCH',
        'evidence': 'نهائي دوري أبطال أوروبا 2013-14',
        'participantId': 'p-human',
      }),
      event('oneTwo:offer', 6, {
        'roundNo': 1,
        'ball': godin,
        'passerId': 'p-human',
        'passTypes': ['FACED_IN_FINAL'],
        'pickDeadlineAt': '2026-11-12T10:00:21.000Z',
      }),
    ]);

    test(
      'a return becomes the ball, and the one who returned it passes next',
      () {
        final round = playOneTwoRally().currentRound! as OneTwoRound;
        expect(round.seed.name, 'راموس');
        expect(round.ball.entityId, 'godin');
        expect(round.passerId, 'p-human');
        expect(round.phase, OneTwoPhase.picking);
        expect(round.offer, ['FACED_IN_FINAL']);
        expect(round.passType, isNull);
        expect(round.deadline, DateTime.utc(2026, 11, 12, 10, 0, 21));
        expect(round.chain.single.evidence, contains('2013-14'));
        expect(round.chain.single.returnedBy, 'p-human');
        expect(round.burned.map((name) => name.entityId), ['ramos', 'godin']);
      },
    );

    test(
      'a miss closes the rally, and the next rally keeps the burned names',
      () {
        final state = applyAll(playOneTwoRally(), [
          event('oneTwo:passed', 7, {
            'roundNo': 1,
            'passType': 'FACED_IN_FINAL',
            'receiverId': 'p-bot',
            'answerDeadlineAt': '2026-11-12T10:00:31.000Z',
            'random': true,
          }),
          event('oneTwo:missed', 8, {
            'roundNo': 1,
            'participantId': 'p-bot',
            'reason': 'TIME_UP',
          }),
        ]);
        final missed = state.currentRound! as OneTwoRound;
        expect(missed.phase, OneTwoPhase.closed);
        expect(missed.missReason, 'TIME_UP');
        expect(missed.deadline, isNull);

        final next =
            applyAll(state, [
                  event('round:start', 9, {
                    'roundNo': 2,
                    'gameType': 'ONE_TWO',
                    'seed': {'entityId': 'modric', 'name': 'مودريتش'},
                    'passerId': 'p-bot',
                  }),
                ]).currentRound!
                as OneTwoRound;
        expect(next.burned.map((name) => name.entityId), [
          'ramos',
          'godin',
          'modric',
        ]);
        expect(next.chain, isEmpty);
      },
    );

    test(
      'a snapshot restores the chain, the ball, the phase and the burned names',
      () {
        final restored = applyBattleSnapshot(playOneTwoRally(), {
          'status': 'IN_PROGRESS',
          'gameType': 'ONE_TWO',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 1,
            'seed': seed,
            'chain': [
              {
                'entity': godin,
                'passType': 'SCORED_IN_SAME_MATCH',
                'returnedBy': 'p-human',
                'evidence': 'نهائي 2014',
              },
            ],
            'ball': godin,
            'passerId': 'p-human',
            'phase': 'ANSWERING',
            'offer': <Object>[],
            'passType': 'FACED_IN_FINAL',
            'deadline': '2026-11-12T10:00:31.000Z',
            'burned': [seed, godin],
            'points': <String, Object>{},
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 7,
        });
        final round = restored.currentRound! as OneTwoRound;
        expect(round.phase, OneTwoPhase.answering);
        expect(round.passType, 'FACED_IN_FINAL');
        expect(round.ball.name, 'جودين');
        expect(round.chain.single.passType, 'SCORED_IN_SAME_MATCH');
        expect(round.burned, hasLength(2));
      },
    );
  });

  group('a thread', () {
    BattleState playThreadRooms() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'THREAD',
        'roomCount': 5,
        'room': {
          'room': 0,
          'question': 'من فاز بنهائي 2014؟',
          'jumping': false,
          'hintAt': '2026-11-12T10:00:20.000Z',
        },
        'roundDeadlineAt': '2026-11-12T10:02:30.000Z',
        'jumpsLeft': 1,
      }),
      event('thread:locked', 3, {
        'roundNo': 1,
        'participantId': 'p-human',
        'lockedUntil': '2026-11-12T10:00:13.000Z',
      }),
      event('thread:progress', 4, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'room': 1,
        'jumped': false,
      }),
      event('thread:progress', 5, {
        'roundNo': 1,
        'participantId': 'p-human',
        'room': 1,
        'jumped': false,
        'question': {
          'room': 1,
          'question': 'من واجههم في ذلك النهائي؟',
          'jumping': false,
          'hintAt': '2026-11-12T10:00:35.000Z',
        },
      }),
    ]);

    test(
      'my right answer brings my next question; the bot shows only as a room number',
      () {
        final round = playThreadRooms().currentRound! as ThreadRound;
        expect(round.yourRoom?.room, 1);
        expect(round.yourRoom?.question, 'من واجههم في ذلك النهائي؟');
        expect(round.yourLockedUntil, isNull);
        expect(round.roomsByParticipant, {'p-human': 1, 'p-bot': 1});
      },
    );

    test(
      'a jump marks me as jumping and spends it; a wrong answer then ends the jump',
      () {
        final jumped = applyAll(playThreadRooms(), [
          event('thread:jumped', 6, {
            'roundNo': 1,
            'participantId': 'p-human',
            'room': 1,
            'question': {
              'room': 1,
              'question': 'من سجّل أول هدف لصالح الفريق الذي واجههم؟',
              'jumping': true,
              'hintAt': '2026-11-12T10:00:50.000Z',
            },
          }),
        ]);
        final jumping = jumped.currentRound! as ThreadRound;
        expect(jumping.jumpsLeft, 0);
        expect(jumping.yourRoom?.isJumping, isTrue);
        expect(jumping.yourRoom?.letter, isNull);
        expect(jumping.yourRoom?.hintAt, DateTime.utc(2026, 11, 12, 10, 0, 50));

        final missed =
            applyAll(jumped, [
                  event('thread:locked', 7, {
                    'roundNo': 1,
                    'participantId': 'p-human',
                    'lockedUntil': '2026-11-12T10:00:40.000Z',
                    'question': {
                      'room': 1,
                      'question': 'من واجههم في ذلك النهائي؟',
                      'jumping': false,
                      'hintAt': '2026-11-12T10:00:35.000Z',
                    },
                  }),
                  event('thread:hint', 8, {
                    'roundNo': 1,
                    'participantId': 'p-human',
                    'room': 1,
                    'letter': 'أ',
                  }),
                ]).currentRound!
                as ThreadRound;
        expect(missed.yourRoom?.isJumping, isFalse);
        expect(missed.yourRoom?.question, 'من واجههم في ذلك النهائي؟');
        expect(missed.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 40));
        expect(missed.yourRoom?.letter, 'أ');
      },
    );

    test(
      'a snapshot restores my room, the rooms of everyone and my lockout',
      () {
        final restored = applyBattleSnapshot(playThreadRooms(), {
          'status': 'IN_PROGRESS',
          'gameType': 'THREAD',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 1,
            'roomCount': 5,
            'room': {
              'room': 3,
              'question': 'ما جنسيته؟',
              'jumping': false,
              'hintAt': null,
              'letter': 'إ',
            },
            'jumpsLeft': 0,
            'lockedUntil': '2026-11-12T10:01:00.000Z',
            'rooms': {'p-human': 3, 'p-bot': 4},
            'roundDeadlineAt': '2026-11-12T10:02:30.000Z',
            'phase': 'OPEN',
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 9,
        });
        final round = restored.currentRound! as ThreadRound;
        expect(round.yourRoom?.letter, 'إ');
        expect(round.roomsByParticipant['p-bot'], 4);
        expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 1));
        expect(round.isClosed, isFalse);
      },
    );
  });

  group('a bridge board', () {
    final clubs = [
      for (var index = 0; index < 9; index++)
        {'entityId': 'club$index', 'name': 'نادي $index'},
    ];
    BattleState playBridgeLines() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'BRIDGE',
        'size': 3,
        'clubs': clubs,
        'lines': [
          {'line': 0, 'from': 0, 'to': 1},
          {'line': 2, 'from': 3, 'to': 4},
          {'line': 6, 'from': 0, 'to': 3},
          {'line': 7, 'from': 1, 'to': 4},
        ],
        'firstPickerId': 'p-human',
        'goalsSince': '2012-13',
      }),
      event('bridge:turn', 3, {
        'roundNo': 1,
        'participantId': 'p-human',
        'pickDeadlineAt': '2026-11-12T10:00:08.000Z',
      }),
      event('bridge:question', 4, {
        'roundNo': 1,
        'line': 7,
        'clubs': [clubs[1], clubs[4]],
        'auto': false,
        'answerDeadlineAt': '2026-11-12T10:00:20.000Z',
      }),
      event('bridge:drawn', 5, {
        'roundNo': 1,
        'line': 7,
        'participantId': 'p-human',
        'right': true,
        'result': 'RIGHT',
        'scorer': {'entityId': 'kane', 'name': 'كين'},
        'evidence': ['مباراة ١', 'مباراة ٢'],
        'squares': [
          {'square': 0, 'ownerId': 'p-human'},
        ],
        'scores': {'p-human': 1},
      }),
      event('bridge:turn', 6, {
        'roundNo': 1,
        'participantId': 'p-human',
        'pickDeadlineAt': '2026-11-12T10:00:30.000Z',
      }),
    ]);

    test('a right line closes a square for its player, who picks again', () {
      final round = playBridgeLines().currentRound! as BridgeRound;
      expect(round.goalsSince, '2012-13');
      expect(round.clubs, hasLength(9));
      expect(round.squares, ['p-human', null, null, null]);
      expect(round.drawn[7]?.scorer?.name, 'كين');
      expect(round.drawn[7]?.evidence, hasLength(2));
      expect(round.points, {'p-human': 1});
      expect(round.turnId, 'p-human');
      expect(round.phase, BridgePhase.picking);
      expect(round.line, isNull);
      expect(round.deadline, DateTime.utc(2026, 11, 12, 10, 0, 30));
    });

    test(
      'a question puts the picked line in answering, and a grey line is drawn for nobody',
      () {
        final state = applyAll(playBridgeLines(), [
          event('bridge:question', 7, {
            'roundNo': 1,
            'line': 0,
            'clubs': [clubs[0], clubs[1]],
            'auto': true,
            'answerDeadlineAt': '2026-11-12T10:00:42.000Z',
          }),
        ]);
        final answering = state.currentRound! as BridgeRound;
        expect(answering.phase, BridgePhase.answering);
        expect(answering.line, 0);

        final drawn =
            applyAll(state, [
                  event('bridge:drawn', 8, {
                    'roundNo': 1,
                    'line': 0,
                    'participantId': 'p-human',
                    'right': false,
                    'result': 'WRONG',
                    'entity': {'entityId': 'messi', 'name': 'ميسي'},
                    'squares': <Object>[],
                    'scores': {'p-human': 1},
                  }),
                ]).currentRound!
                as BridgeRound;
        expect(drawn.drawn[0]?.isRight, isFalse);
        expect(drawn.drawn[0]?.scorer, isNull);
        expect(drawn.line, isNull);
      },
    );

    test(
      'a snapshot restores the lines, the squares, the turn and the phase',
      () {
        final restored = applyBattleSnapshot(playBridgeLines(), {
          'status': 'IN_PROGRESS',
          'gameType': 'BRIDGE',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 1,
            'size': 3,
            'clubs': clubs,
            'goalsSince': '2012-13',
            'lines': [
              {'line': 0, 'from': 0, 'to': 1, 'drawnBy': null, 'right': null},
              {
                'line': 7,
                'from': 1,
                'to': 4,
                'drawnBy': 'p-human',
                'right': true,
                'scorer': {'entityId': 'kane', 'name': 'كين'},
                'evidence': ['مباراة ١', 'مباراة ٢'],
              },
              {
                'line': 6,
                'from': 0,
                'to': 3,
                'drawnBy': 'p-bot',
                'right': false,
              },
            ],
            'squares': ['p-human', null, null, null],
            'turnId': 'p-bot',
            'phase': 'ANSWERING',
            'line': 0,
            'deadline': '2026-11-12T10:00:42.000Z',
            'points': {'p-human': 1},
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 8,
        });
        final round = restored.currentRound! as BridgeRound;
        expect(round.phase, BridgePhase.answering);
        expect(round.turnId, 'p-bot');
        expect(round.line, 0);
        expect(round.drawn.keys, unorderedEquals([7, 6]));
        expect(round.drawn[6]?.isRight, isFalse);
        expect(round.drawn[7]?.scorer?.entityId, 'kane');
        expect(round.squares.first, 'p-human');
        expect(round.points, {'p-human': 1});
      },
    );
  });

  group('a vault round', () {
    BattleState playVaultRound() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'VAULT',
        'questions': ['سؤال ١؟', 'سؤال ٢؟', 'سؤال ٣؟', 'سؤال ٤؟'],
        'slotCount': 4,
        'roundDeadlineAt': '2026-11-12T10:02:00.000Z',
        'firstLeakAt': '2026-11-12T10:00:45.000Z',
      }),
      event('vault:tried', 3, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'tries': 1,
      }),
      event('vault:leak', 4, {
        'roundNo': 1,
        'position': 2,
        'answer': 23,
        'nextLeakAt': '2026-11-12T10:01:00.000Z',
      }),
    ]);

    test('the questions, the opponent try count and a leaked answer', () {
      final round = playVaultRound().currentRound! as VaultRound;
      expect(round.questions, hasLength(4));
      expect(round.slotCount, 4);
      expect(round.triesByParticipant, {'p-bot': 1});
      expect(round.leakedAnswers.single.position, 2);
      expect(round.leakedAnswers.single.answer, 23);
      expect(round.nextLeakAt, DateTime.utc(2026, 11, 12, 10, 1));
    });

    test('the last leak clears the next leak time', () {
      final state = applyAll(playVaultRound(), [
        event('vault:leak', 5, {
          'roundNo': 1,
          'position': 0,
          'answer': 11,
          'nextLeakAt': null,
        }),
      ]);
      final round = state.currentRound! as VaultRound;
      expect(round.leakedAnswers.map((leak) => leak.answer), [23, 11]);
      expect(round.nextLeakAt, isNull);
    });

    test('a snapshot restores leaks, tries and your own lockout', () {
      final restored = applyBattleSnapshot(playVaultRound(), {
        'status': 'IN_PROGRESS',
        'gameType': 'VAULT',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'currentRound': {
          'roundNo': 1,
          'questions': ['سؤال ١؟', 'سؤال ٢؟', 'سؤال ٣؟', 'سؤال ٤؟'],
          'slotCount': 4,
          'leaked': [
            {'position': 2, 'answer': 23},
          ],
          'tries': {'p-human': 2, 'p-bot': 1},
          'lockedUntil': '2026-11-12T10:00:50.000Z',
          'roundDeadlineAt': '2026-11-12T10:02:00.000Z',
          'nextLeakAt': '2026-11-12T10:01:00.000Z',
        },
        'rounds': <Object>[],
        'scores': <Object>[],
        'seq': 6,
      });
      final round = restored.currentRound! as VaultRound;
      expect(round.triesByParticipant, {'p-human': 2, 'p-bot': 1});
      expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 50));
      expect(round.leakedAnswers.single.answer, 23);
    });
  });

  group('a mines round', () {
    final criteria = [
      {
        'kind': 'CLUB',
        'entity': {'entityId': 'arsenal', 'name': 'Arsenal'},
      },
      {'kind': 'DECADE', 'fromYear': 2000},
    ];
    Map<String, Object?> mine(String id, {bool auto = false}) => {
      'player': {'entityId': id, 'name': id},
      'auto': auto,
      'exploded': false,
    };
    List<Map<String, Object?>> counts(String field, int human, int bot) => [
      {'participantId': 'p-human', field: human},
      {'participantId': 'p-bot', field: bot},
    ];

    BattleState playMinesRound() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'MINES',
        'criteria': criteria,
        'answerCount': 30,
        'minesPerPlayer': 3,
        'hearts': 3,
        'buryDeadlineAt': '2026-11-12T10:00:30.000Z',
        'firstTurnParticipantId': 'p-bot',
      }),
      event('mines:turn', 3, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'turnNo': 1,
        'turnDeadlineAt': '2026-11-12T10:00:40.000Z',
        'yourMines': [mine('henry'), mine('pires', auto: true)],
      }),
      event('mines:answered', 4, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'outcome': 'MINE',
        'player': {'entityId': 'henry', 'name': 'henry'},
        'buriedBy': 'p-human',
        'hearts': counts('hearts', 3, 2),
        'answersLeft': 29,
        'minesLeft': counts('minesLeft', 2, 3),
      }),
      event('mines:turn', 5, {
        'roundNo': 1,
        'participantId': 'p-human',
        'turnNo': 2,
        'turnDeadlineAt': '2026-11-12T10:00:50.000Z',
      }),
      event('mines:scanned', 6, {
        'roundNo': 1,
        'participantId': 'p-human',
        'turnDeadlineAt': '2026-11-12T10:00:47.000Z',
        'result': 'CLEAR',
      }),
    ]);

    test(
      'burying, the first turn with your mines, an explosion and a scan',
      () {
        final state = playMinesRound();
        expect(state.phase, BattlePhase.inProgress);
        final round = state.currentRound! as MinesRound;
        expect(round.phase, MinesPhase.turns);
        expect(round.criteria.last.kind, MinesCriterionKind.decade);
        expect(round.criteria.last.fromYear, 2000);
        expect(round.yourMines.map((m) => m.player.entityId), [
          'henry',
          'pires',
        ]);
        expect(round.yourMines.first.hasExploded, isTrue);
        expect(round.yourMines.last.wasBuriedByServer, isTrue);
        expect(round.explodedMines.single.buriedByParticipantId, 'p-human');
        expect(round.heartsByParticipant, {'p-human': 3, 'p-bot': 2});
        expect(round.answersLeft, 29);
        expect(round.turnParticipantId, 'p-human');
        expect(round.turnDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 47));
        expect(round.lastScanResult, MineScanResult.clear);
      },
    );

    test('a snapshot restores the round without the other player\'s mines', () {
      final restored = applyBattleSnapshot(playMinesRound(), {
        'status': 'IN_PROGRESS',
        'gameType': 'MINES',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'currentRound': {
          'roundNo': 1,
          'criteria': criteria,
          'answerCount': 30,
          'phase': 'TURNS',
          'buryDeadlineAt': '2026-11-12T10:00:30.000Z',
          'yourMines': [mine('henry'), mine('pires')],
          'wrongTriesLeft': 2,
          'exploded': [
            {
              'buriedBy': 'p-human',
              'player': {'entityId': 'henry', 'name': 'henry'},
            },
          ],
          'said': [
            {
              'participantId': 'p-bot',
              'outcome': 'MINE',
              'player': {'entityId': 'henry', 'name': 'henry'},
            },
            {'participantId': 'p-human', 'outcome': 'TIMEOUT'},
          ],
          'hearts': counts('hearts', 2, 2),
          'answersLeft': 29,
          'minesLeft': counts('minesLeft', 2, 3),
          'turnOf': 'p-bot',
          'turnNo': 3,
          'detectorUsesLeft': 0,
          'deadlines': {'turnDeadlineAt': '2026-11-12T10:01:00.000Z'},
        },
        'rounds': <Object>[],
        'scores': <Object>[],
        'seq': 9,
      });
      final round = restored.currentRound! as MinesRound;
      expect(round.phase, MinesPhase.turns);
      expect(round.saidAnswers.last.outcome, MinesAnswerOutcome.timeout);
      expect(round.saidAnswers.last.player, isNull);
      expect(round.wrongTriesLeft, 2);
      expect(round.detectorUsesLeft, 0);
      expect(round.turnNo, 3);
      expect(round.heartsByParticipant['p-human'], 2);
    });
  });

  test('a grid round: turns, claims and a board from a snapshot', () {
    Map<String, Object?> criterion(String kind, String id) => {
      'kind': kind,
      'entity': {'entityId': id, 'name': id},
    };
    final rows = [
      for (final id in ['a', 'b', 'c']) criterion('CLUB', id),
    ];
    final cols = [
      for (final id in ['x', 'y', 'z']) criterion('NATIONALITY', id),
    ];

    final state = applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'GRID',
        'rows': rows,
        'cols': cols,
        'firstTurnParticipantId': 'p-human',
      }),
      event('grid:turn', 3, {
        'roundNo': 1,
        'participantId': 'p-human',
        'turnDeadlineAt': '2026-11-12T10:00:30.000Z',
        'attemptsLeft': 1,
      }),
      event('grid:claimed', 4, {
        'roundNo': 1,
        'cell': {'row': 0, 'col': 2},
        'participantId': 'p-human',
        'player': {'entityId': 'e-1', 'name': 'Salah'},
      }),
    ]);
    final grid = state.currentRound! as GridRound;
    expect(grid.cellOwners, {const GridCell(row: 0, col: 2): 'p-human'});
    expect(grid.attemptsLeft, 1);

    final restored = applyBattleSnapshot(state, {
      'status': 'IN_PROGRESS',
      'gameType': 'GRID',
      'mode': 'MATCHMAKING',
      'players': [humanPlayerJson, botPlayerJson],
      'currentRound': {
        'roundNo': 1,
        'rows': rows,
        'cols': cols,
        'phase': 'TURN',
        'board': [
          {
            'cell': {'row': 0, 'col': 2},
            'owner': 'p-human',
          },
          {
            'cell': {'row': 1, 'col': 1},
            'owner': null,
          },
        ],
        'turnOf': 'p-bot',
        'attemptsLeft': 1,
        'deadlines': {'turnDeadlineAt': '2026-11-12T10:00:45.000Z'},
      },
      'rounds': <Object>[],
      'scores': <Object>[],
      'seq': 6,
    });
    final restoredGrid = restored.currentRound! as GridRound;
    expect(restoredGrid.cellOwners, hasLength(1));
    expect(restoredGrid.turnParticipantId, 'p-bot');
  });

  test(
    'rock-paper-scissors: a tie, a winner, then the winner starts the grid',
    () {
      Map<String, Object?> pick(String participantId, String choice) => {
        'participantId': participantId,
        'choice': choice,
        'auto': false,
      };
      final picking = applyAll(foundBattle(), [
        event('battle:started', 2, {
          'startedAt': '2026-11-12T10:00:03.000Z',
          'players': [humanPlayerJson, botPlayerJson],
        }),
        event('battle:rps-start', 3, {
          'attempt': 1,
          'pickDeadlineAt': '2026-11-12T10:00:08.000Z',
        }),
        event('battle:rps-result', 4, {
          'attempt': 1,
          'picks': [pick('p-human', 'ROCK'), pick('p-bot', 'ROCK')],
          'winnerId': null,
          'decidedBy': null,
        }),
        event('battle:rps-start', 5, {
          'attempt': 2,
          'pickDeadlineAt': '2026-11-12T10:00:15.000Z',
        }),
      ]);
      expect(picking.phase, BattlePhase.pickingFirst);
      expect(picking.firstMoverDuel!.attempt, 2);
      expect(picking.firstMoverDuel!.hasPicked, isFalse);
      expect(picking.firstMoverDuel!.results.single.winnerId, isNull);

      final decided = applyAll(picking, [
        event('battle:rps-result', 6, {
          'attempt': 2,
          'picks': [
            pick('p-human', 'PAPER'),
            {'participantId': 'p-bot', 'choice': 'ROCK', 'auto': true},
          ],
          'winnerId': 'p-human',
          'decidedBy': 'RPS',
        }),
      ]);
      expect(decided.firstMoverParticipantId, 'p-human');
      expect(decided.firstMoverDuel!.pickDeadlineAt, isNull);
      expect(
        decided.firstMoverDuel!.results.last.picks.last.wasPickedByServer,
        isTrue,
      );

      final started = applyAll(decided, [
        event('round:start', 7, {
          'roundNo': 1,
          'gameType': 'GRID',
          'rows': const <Object?>[],
          'cols': const <Object?>[],
          'firstTurnParticipantId': 'p-human',
        }),
      ]);
      expect(started.phase, BattlePhase.inProgress);
      expect(started.firstMoverDuel, isNull);
      expect(started.firstMoverParticipantId, 'p-human');
    },
  );

  test(
    'a snapshot during rock-paper-scissors keeps the duel, not a finished battle',
    () {
      final state = applyBattleSnapshot(foundBattle(), {
        'status': 'PICKING_FIRST',
        'gameType': 'GRID',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'firstMover': {
          'attempt': 2,
          'pickDeadlineAt': '2026-11-12T10:00:15.000Z',
          'youPicked': true,
          'attempts': [
            {
              'attempt': 1,
              'picks': [
                {
                  'participantId': 'p-human',
                  'choice': 'SCISSORS',
                  'auto': false,
                },
                {'participantId': 'p-bot', 'choice': 'SCISSORS', 'auto': false},
              ],
              'winnerId': null,
            },
          ],
        },
        'rounds': const <Object?>[],
        'scores': const <Object?>[],
        'seq': 9,
      });
      expect(state.phase, BattlePhase.pickingFirst);
      expect(state.firstMoverDuel!.attempt, 2);
      expect(state.firstMoverDuel!.hasPicked, isTrue);
      expect(
        state.firstMoverDuel!.results.single.picks.first.choice,
        RockPaperScissorsChoice.scissors,
      );
    },
  );

  test('completion, forfeits and other battles', () {
    final state = applyAll(foundBattle(), [
      event('player:forfeited', 2, {
        'participantId': 'p-bot',
        'reason': 'NOT_READY',
      }),
      event('battle:completed', 3, {
        'endReason': 'FORFEIT',
        'you': {'placement': 1, 'outcome': 'WIN', 'score': 0},
        'placements': [
          {'participantId': 'p-human', 'placement': 1, 'score': 0},
          {'participantId': 'p-bot', 'placement': 2, 'score': 0},
        ],
        'pointsPending': false,
      }),
    ]);
    final otherBattle = parseBattleServerEvent('round:clue', {
      ...battleEnvelope('round:clue', 4, {
        'roundNo': 1,
        'index': 1,
        'clue': 'x',
      }),
      'battleId': 'another-battle',
    });

    expect(state.findPlayer('p-bot')?.hasForfeited, isTrue);
    expect(state.phase, BattlePhase.completed);
    expect(state.isFinished, isTrue);
    expect(state.completion?.yourOutcome, BattleOutcome.win);
    expect(applyBattleEvent(state, otherBattle), same(state));
  });

  group('an imposter round', () {
    Map<String, Object?> start({required bool isImposter}) => {
      'roundNo': 1,
      'gameType': 'IMPOSTER',
      'order': ['p-human', 'p-bot'],
      'clueRounds': 1,
      'maxClueLength': 40,
      'isImposter': isImposter,
      if (!isImposter) 'secret': {'entityId': 'e-messi', 'name': 'Messi'},
    };

    BattleState playClues({required bool isImposter}) =>
        applyAll(foundBattle(), [
          event('round:start', 2, start(isImposter: isImposter)),
          event('imposter:turn', 3, {
            'roundNo': 1,
            'participantId': 'p-human',
            'clueRound': 1,
            'clueDeadlineAt': '2026-11-12T10:00:20.000Z',
          }),
          event('imposter:clue', 4, {
            'roundNo': 1,
            'participantId': 'p-human',
            'clueRound': 1,
            'text': 'Argentina',
          }),
          event('imposter:clue', 5, {
            'roundNo': 1,
            'participantId': 'p-bot',
            'clueRound': 1,
            'text': null,
          }),
        ]);

    test('the imposter never has the secret; everyone else does', () {
      final imposter =
          playClues(isImposter: true).currentRound! as ImposterRound;
      expect(imposter.isImposter, isTrue);
      expect(imposter.secret, isNull);
      final other = playClues(isImposter: false).currentRound! as ImposterRound;
      expect(other.secret?.name, 'Messi');
    });

    test('clues arrive in order, a missed turn is kept as no clue', () {
      final round = playClues(isImposter: false).currentRound! as ImposterRound;
      expect(round.phase, ImposterPhase.clues);
      expect(round.turn?.participantId, 'p-human');
      expect(round.clues.map((clue) => clue.text), ['Argentina', null]);
    });

    test('votes show who voted, not for whom, until the reveal', () {
      final voting = applyAll(playClues(isImposter: false), [
        event('imposter:vote-open', 6, {
          'roundNo': 1,
          'voteDeadlineAt': '2026-11-12T10:01:00.000Z',
        }),
        event('imposter:voted', 7, {'roundNo': 1, 'participantId': 'p-bot'}),
        event('imposter:voted', 8, {'roundNo': 1, 'participantId': 'p-bot'}),
      ]);
      final round = voting.currentRound! as ImposterRound;
      expect(round.phase, ImposterPhase.voting);
      expect(round.turn, isNull);
      expect(round.votedParticipantIds, ['p-bot']);
      expect(round.votes, isNull);
      expect(round.imposterId, isNull);
    });

    test(
      'a caught imposter opens the last guess; an escape closes the round',
      () {
        ImposterRound reveal({required bool caught}) =>
            applyAll(playClues(isImposter: false), [
                  event('imposter:revealed', 6, {
                    'roundNo': 1,
                    'imposterId': 'p-bot',
                    'votes': {
                      'p-human': caught ? 'p-bot' : 'p-human',
                      'p-bot': null,
                    },
                    'caught': caught,
                    if (caught) 'guessDeadlineAt': '2026-11-12T10:01:15.000Z',
                  }),
                ]).currentRound!
                as ImposterRound;

        final caught = reveal(caught: true);
        expect(caught.phase, ImposterPhase.guessing);
        expect(caught.imposterId, 'p-bot');
        expect(caught.guessDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 15));
        final escaped = reveal(caught: false);
        expect(escaped.phase, ImposterPhase.closed);
        expect(escaped.guessDeadlineAt, isNull);
      },
    );

    test(
      'a snapshot restores the secret, the clues, who voted and my vote',
      () {
        final restored = applyBattleSnapshot(foundBattle(), {
          'status': 'IN_PROGRESS',
          'gameType': 'IMPOSTER',
          'mode': 'ROOM',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 1,
            'order': ['p-human', 'p-bot'],
            'clueRounds': 1,
            'maxClueLength': 40,
            'phase': 'VOTING',
            'isImposter': false,
            'secret': {'entityId': 'e-messi', 'name': 'Messi'},
            'turn': null,
            'clues': [
              {'participantId': 'p-human', 'clueRound': 1, 'text': 'Argentina'},
              {'participantId': 'p-bot', 'clueRound': 1, 'text': null},
            ],
            'voted': ['p-bot'],
            'myVote': 'p-bot',
            'voteDeadlineAt': '2026-11-12T10:01:00.000Z',
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 9,
        });
        final round = restored.currentRound! as ImposterRound;
        expect(round.phase, ImposterPhase.voting);
        expect(round.secret?.name, 'Messi');
        expect(round.clues, hasLength(2));
        expect(round.votedParticipantIds, ['p-bot']);
        expect(round.yourVote, 'p-bot');
        expect(round.votes, isNull);
      },
    );
  });
}
