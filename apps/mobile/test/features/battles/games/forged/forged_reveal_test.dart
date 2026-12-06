import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_reveal.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_reveal_reader.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_reveal_texts.dart';

import 'forged_reveal_fixtures.dart';
import 'forged_screen_fixtures.dart';

void main() {
  RoundEnded withReveal(Map<String, Object?> reveal) {
    final ended = buildForgedRevealEnded(isArabic: false, found: true);
    return RoundEnded(
      serverTime: ended.serverTime,
      battleId: ended.battleId,
      seq: ended.seq,
      roundNo: ended.roundNo,
      questionId: ended.questionId,
      winnerParticipantIds: ended.winnerParticipantIds,
      reveal: reveal,
      pointsByParticipant: ended.pointsByParticipant,
      scores: ended.scores,
    );
  }

  test('reads both cards: the lie, its truth, the verdict and the points', () {
    final reveal = tryReadForgedReveal(
      buildForgedRevealEnded(isArabic: false, found: true),
    )!;
    final mine = reveal.cardInvestigatedBy('p-human')!;
    expect(mine.forgerId, 'p-bot');
    expect(mine.lie?.slotId, 'H5');
    expect(mine.lie?.part, ForgedPart.lineup);
    expect(mine.lie?.lie.name, 'Isco');
    expect(mine.lie?.truth?.name, 'Khedira');
    expect(mine.verdict.kind, ForgedVerdictKind.accuse);
    expect(mine.outcome, ForgedOutcome.foundAndNamed);
    expect(mine.investigatorPoints, 3);
    expect(reveal.cardInvestigatedBy('p-bot')?.forgerPoints, 2);
  });

  test('another game\'s reveal with cards is not read as FORGED', () {
    expect(
      tryReadForgedReveal(
        withReveal({
          'cards': [
            {'participantId': 'p-1', 'cardNo': 1},
          ],
        }),
      ),
      isNull,
    );
    expect(tryReadForgedReveal(withReveal({'readings': []})), isNull);
  });

  test(
    'a lost verdict is told apart: time up, bluffed, clean called wrong',
    () {
      final card = forgedSampleCard(false);
      ForgedRevealCard fooled({ForgedVerdictKind? kind, bool hasLie = true}) =>
          ForgedRevealCard(
            investigatorId: 'p-human',
            forgerId: 'p-bot',
            card: card,
            lie: hasLie
                ? ForgedLie(
                    slotId: 'H5',
                    part: ForgedPart.lineup,
                    lie: card.homeLineup.bench[1],
                    isAuto: false,
                  )
                : null,
            verdict: ForgedVerdict(kind: kind),
            outcome: ForgedOutcome.fooled,
            pointsByParticipant: const {'p-bot': 2},
          );
      expect(findVerdictLook(fooled()), ForgedVerdictLook.timeout);
      expect(
        findVerdictLook(fooled(kind: ForgedVerdictKind.accuse, hasLie: false)),
        ForgedVerdictLook.bluffed,
      );
      expect(
        findVerdictLook(fooled(kind: ForgedVerdictKind.clean)),
        ForgedVerdictLook.cleanWrong,
      );
      expect(
        findVerdictLook(fooled(kind: ForgedVerdictKind.accuse)),
        ForgedVerdictLook.missed,
      );
    },
  );

  test('slot ids name their kind, team and part', () {
    final card = forgedSampleCard(false);
    expect(findForgedSlotKind('G1A'), ForgedSlotKind.assist);
    expect(findForgedSlotKind('G12S'), ForgedSlotKind.scorer);
    expect(findForgedSlotKind('AC'), ForgedSlotKind.captain);
    expect(findForgedSlotKind('A7'), ForgedSlotKind.starter);
    expect(findTeamOfSlot(card, 'G0S'), ForgedTeam.away);
    expect(findTeamOfSlot(card, 'H3'), ForgedTeam.home);
    expect(findCaptainStarterSlotId(card, ForgedTeam.away), 'A6');
    expect(findPartOfSlot('HC'), ForgedPart.captain);
  });
}
