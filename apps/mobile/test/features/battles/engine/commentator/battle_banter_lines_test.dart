import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/presentation/view_models/commentator/battle_banter_lines.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/commentator/battle_banter_moment.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

void main() {
  final english = lookupAppLocalizations(const Locale('en'));
  final arabic = lookupAppLocalizations(const Locale('ar'));

  group('battleBanterLinesOf', () {
    test('each moment has its declared group size', () {
      const sizes = {
        BattleBanterMoment.comeback: 2,
        BattleBanterMoment.lastRound: 2,
        BattleBanterMoment.losingBig: 6,
        BattleBanterMoment.losing: 4,
        BattleBanterMoment.level: 3,
        BattleBanterMoment.winningBig: 4,
        BattleBanterMoment.winning: 3,
      };
      for (final entry in sizes.entries) {
        expect(
          battleBanterLinesOf(english, entry.key),
          hasLength(entry.value),
          reason: '${entry.key}',
        );
        expect(
          battleBanterLinesOf(arabic, entry.key),
          hasLength(entry.value),
          reason: '${entry.key}',
        );
      }
    });

    test('lines are localized', () {
      expect(
        battleBanterLinesOf(arabic, BattleBanterMoment.comeback).first,
        isNot(battleBanterLinesOf(english, BattleBanterMoment.comeback).first),
      );
    });
  });

  group('pickBattleBanterLine', () {
    test('the same input always picks the same line', () {
      for (final l10n in [english, arabic]) {
        final first = pickBattleBanterLine(
          l10n,
          BattleBanterMoment.losingBig,
          battleId: 'battle-42',
          roundNo: 3,
        );
        final second = pickBattleBanterLine(
          l10n,
          BattleBanterMoment.losingBig,
          battleId: 'battle-42',
          roundNo: 3,
        );
        expect(second, first);
      }
    });

    test('a different round can pick another line', () {
      final lines = <String>{
        for (var roundNo = 1; roundNo <= 12; roundNo++)
          pickBattleBanterLine(
            english,
            BattleBanterMoment.losingBig,
            battleId: 'battle-42',
            roundNo: roundNo,
          ),
      };
      expect(lines.length, greaterThan(1));
    });

    test('previousLine is never returned when the group has another line', () {
      const moments = BattleBanterMoment.values;
      for (final l10n in [english, arabic]) {
        for (final moment in moments) {
          final lines = battleBanterLinesOf(l10n, moment);
          for (var roundNo = 1; roundNo <= 12; roundNo++) {
            final previous = pickBattleBanterLine(
              l10n,
              moment,
              battleId: 'battle-$roundNo',
              roundNo: roundNo,
            );
            final next = pickBattleBanterLine(
              l10n,
              moment,
              battleId: 'battle-$roundNo',
              roundNo: roundNo,
              previousLine: previous,
            );
            expect(next, isNot(previous), reason: '$moment round $roundNo');
            expect(lines, contains(next));
          }
        }
      }
    });
  });
}
