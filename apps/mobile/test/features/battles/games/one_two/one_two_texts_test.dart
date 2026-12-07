import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Every pass type the server can offer (08 §15.4, WEBSOCKET.md `oneTwo:pass`).
const serverPassTypes = [
  'FACED_IN_FINAL',
  'FACED_IN_KNOCKOUT',
  'SCORED_IN_SAME_MATCH',
  'ASSIST_GIVEN',
  'ASSIST_RECEIVED',
  'SCORED_AGAINST',
  'CONCEDED_TO',
  'WON_FINAL_WITH',
  'BEAT_IN_FINAL',
  'LOST_FINAL_TO',
  'BEAT_CLUB_IN_FINAL',
  'LOST_FINAL_TO_CLUB',
  'SCORED_FOR_IN_FINAL',
  'FINAL_SCORER_FOR',
  'SCORED_AGAINST_IN_FINAL',
  'CONCEDED_IN_FINAL_TO',
]; // dart format off

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    test('every pass type has a chip and two wordings in ${locale.languageCode}', () async {
      final l10n = await AppLocalizations.delegate.load(locale);
      for (final passType in serverPassTypes) {
        expect(describePassChip(passType, l10n), isNot(passType));
        final first = describePassQuestion(passType, 'راموس', l10n, passNo: 2);
        final second = describePassQuestion(passType, 'راموس', l10n, passNo: 3);
        expect(first, contains('راموس'), reason: passType);
        expect(second, contains('راموس'), reason: passType);
        expect(first, isNot(second), reason: '$passType has one wording');
      }
    });
  }

  test('a type the app does not know yet shows by its code', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ar'));
    expect(describePassQuestion('NEW_TYPE', 'راموس', l10n), 'NEW_TYPE');
  });
}
