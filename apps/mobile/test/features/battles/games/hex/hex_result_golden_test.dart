import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/hex/domain/models/hex_race_outcome.dart';

import '../../support/battle_session_harness.dart';
import 'hex_sample_board.dart';
import 'hex_screen_fixtures.dart';

/// `HexResult`: the board as last seen, then the server's reveal.
void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    Future<void> matches(String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/hex_${name}_$lang.png'),
    );

    for (final (name, mine, theirs, path, winners, lastCell, lastBy, player)
        in [
          (
            'result_won',
            {6, 10, 11, 12, 13, 14, 15, 19},
            {2, 7, 8, 17, 22},
            [10, 11, 12, 13, 14],
            ['p-human'],
            14,
            'p-human',
            hexName('لويس دياز', 'Luis Díaz', isAr),
          ),
          (
            'result_lost',
            {10, 11, 14, 15, 16, 19},
            {2, 7, 8, 12, 13, 17, 22},
            [2, 7, 12, 17, 22],
            ['p-bot'],
            22,
            'p-bot',
            hexName('ثيو هيرنانديز', 'Theo Hernández', isAr),
          ),
          (
            'result_max',
            {0, 5, 6, 10, 11, 14, 16, 19, 24},
            {2, 4, 7, 8, 12, 13, 17, 18, 21},
            <int>[],
            <String>[],
            24,
            'p-human',
            hexName('سيسك فابريجاس', 'Cesc Fàbregas', isAr),
          ),
        ]) {
      testWidgets('HexResult $name ($lang)', (tester) async {
        final show = await pumpHexScreen(
          tester,
          BattleSessionHarness(),
          locale: locale,
        );
        final owners = hexResultOwners(mine, theirs);
        await show(
          buildHexBattleState(
            isArabic: isAr,
            currentRound: buildHexRound(
              isAr,
              owners: owners,
              picks: name == 'result_max' ? 60 : 14,
              clearsLeft: name == 'result_lost'
                  ? const {'p-human': 1, 'p-bot': 0}
                  : const {'p-human': 0, 'p-bot': 1},
              lastRace: HexRaceOutcome(
                cell: lastCell,
                question: '',
                winnerId: lastBy,
                player: player,
              ),
            ),
          ),
        );
        await show(
          buildHexBattleState(
            isArabic: isAr,
            finishedRounds: [
              buildHexEnded(
                outcome: winners.isEmpty ? 'MAX_PICKS' : 'CONNECTED',
                owners: owners,
                path: path,
                winners: winners,
              ),
            ],
          ),
        );
        await matches(name);
      });
    }
  }
}
