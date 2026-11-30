import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal_reader.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_room_summary.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_end_view.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_pick_view.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_reveal_view.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_write_view.dart';

import 'exclusive_screen_fixtures.dart';

ExclusiveRound _pickingRound() => ExclusiveRound(
  roundNo: 2,
  captainId: 'me',
  order: const ['me', 'ahmed', 'karim', 'youssef'],
  lists: const [
    ExclusiveListOption(
      title: 'الفايزين بالكرة الذهبية من 2000 لـ 2025',
      answerCount: 14,
    ),
    ExclusiveListOption(
      title: 'قايمة إسبانيا اللي كسبت كأس العالم 2010',
      answerCount: 23,
    ),
    ExclusiveListOption(
      title: 'مدربين كسبوا دوري الأبطال من 2000',
      answerCount: 9,
    ),
  ],
  pickDeadlineAt: exclusiveNow.add(const Duration(seconds: 8)),
);

ExclusiveRound _writingRound() => ExclusiveRound(
  roundNo: 2,
  captainId: 'me',
  order: const ['me', 'ahmed', 'karim', 'youssef'],
  lists: const [],
  pickDeadlineAt: null,
  phase: ExclusivePhase.writing,
  picked: ExclusivePickedList(
    list: 1,
    title: 'قايمة إسبانيا اللي كسبت كأس العالم 2010',
    answerCount: 23,
    slots: 3,
    readSlot: 2,
    readsPerRound: 1,
    writeDeadlineAt: exclusiveNow.add(const Duration(seconds: 11)),
  ),
  progressByParticipant: const {
    'ahmed': ExclusiveProgress(filled: 3, isLocked: true),
    'karim': ExclusiveProgress(filled: 3, isLocked: true),
  },
  entries: const [
    ExclusiveEntry(slot: 0, kind: ExclusiveEntryKind.name, text: 'إنييستا'),
    ExclusiveEntry(slot: 1, kind: ExclusiveEntryKind.name, text: 'فالديس'),
    ExclusiveEntry(
      slot: 2,
      kind: ExclusiveEntryKind.read,
      text: 'كاسياس',
      targetId: 'karim',
    ),
  ],
);

BattleCompleted _completion() => BattleCompleted(
  serverTime: exclusiveNow,
  battleId: 'b-1',
  seq: 9,
  endReason: 'COMPLETED',
  yourOutcome: BattleOutcome.win,
  yourPlacement: 1,
  arePointsPending: false,
  placements: const [
    ParticipantPlacement(participantId: 'me', placement: 1, score: 11),
    ParticipantPlacement(participantId: 'youssef', placement: 2, score: 8),
    ParticipantPlacement(participantId: 'ahmed', placement: 3, score: 5),
    ParticipantPlacement(participantId: 'karim', placement: 4, score: 2),
  ],
);

void main() {
  for (final code in ['ar', 'en']) {
    final locale = Locale(code);
    final isArabic = code == 'ar';
    String golden(String name) => 'goldens/exclusive_${name}_$code.png';

    testWidgets('ExclusivePick golden ($code)', (tester) async {
      final battle = buildExclusiveRoom(isArabic: isArabic);
      await pumpExclusiveScreen(
        tester,
        ExclusivePickView(
          battle: battle,
          round: _pickingRound(),
          roomCode: 'K7M2QX',
          initialSelectedList: 1,
          onPickList: (_) async {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(ExclusivePickView),
        matchesGoldenFile(golden('pick')),
      );
    });

    testWidgets('ExclusiveWrite golden ($code)', (tester) async {
      await pumpExclusiveScreen(
        tester,
        ExclusiveWriteView(
          battle: buildExclusiveRoom(isArabic: isArabic),
          round: _writingRound(),
          roomCode: 'K7M2QX',
          initialReadTargetId: 'karim',
          onWriteName: (_, _) async => true,
          onReadFriend: (_, _) async => true,
          onClearSlot: (_) async {},
          onLock: () async {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(ExclusiveWriteView),
        matchesGoldenFile(golden('write')),
      );
    });

    testWidgets('ExclusiveReveal golden ($code)', (tester) async {
      await pumpExclusiveScreen(
        tester,
        ExclusiveRevealView(
          battle: buildExclusiveRoom(
            isArabic: isArabic,
            scores: const {'me': 5, 'ahmed': 2, 'karim': 0, 'youssef': -1},
          ),
          reveal: readExclusiveReveal(artboardRevealJson),
          roundNo: 2,
          roomCode: 'K7M2QX',
          initialRevealedCount: 4,
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(ExclusiveRevealView),
        matchesGoldenFile(golden('reveal')),
      );
    });

    testWidgets('ExclusiveEnd golden ($code)', (tester) async {
      final reveal = readExclusiveReveal(artboardRevealJson);
      await pumpExclusiveScreen(
        tester,
        ExclusiveEndView(
          battle: buildExclusiveRoom(
            isArabic: isArabic,
            scores: const {'me': 11, 'ahmed': 5, 'karim': 2, 'youssef': 8},
            completion: _completion(),
          ),
          summary: summarizeExclusiveRounds([reveal, reveal]),
          roomCode: 'K7M2QX',
          onPlayAnother: () {},
          onBackToRoom: () {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(ExclusiveEndView),
        matchesGoldenFile(golden('end')),
      );
    });
  }
}
