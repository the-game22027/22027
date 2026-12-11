import 'package:the_game/l10n/generated/app_localizations.dart';

import 'battle_banter_moment.dart';

/// The localized lines of one moment, in key order.
List<String> battleBanterLinesOf(
  AppLocalizations l10n,
  BattleBanterMoment moment,
) {
  return switch (moment) {
    BattleBanterMoment.losingBig => [
      l10n.battleBanterLosingBig1,
      l10n.battleBanterLosingBig2,
      l10n.battleBanterLosingBig3,
      l10n.battleBanterLosingBig4,
      l10n.battleBanterLosingBig5,
      l10n.battleBanterLosingBig6,
    ],
    BattleBanterMoment.losing => [
      l10n.battleBanterLosing1,
      l10n.battleBanterLosing2,
      l10n.battleBanterLosing3,
      l10n.battleBanterLosing4,
    ],
    BattleBanterMoment.level => [
      l10n.battleBanterLevel1,
      l10n.battleBanterLevel2,
      l10n.battleBanterLevel3,
    ],
    BattleBanterMoment.winning => [
      l10n.battleBanterWinning1,
      l10n.battleBanterWinning2,
      l10n.battleBanterWinning3,
    ],
    BattleBanterMoment.winningBig => [
      l10n.battleBanterWinningBig1,
      l10n.battleBanterWinningBig2,
      l10n.battleBanterWinningBig3,
      l10n.battleBanterWinningBig4,
    ],
    BattleBanterMoment.comeback => [
      l10n.battleBanterComeback1,
      l10n.battleBanterComeback2,
    ],
    BattleBanterMoment.lastRound => [
      l10n.battleBanterLastRound1,
      l10n.battleBanterLastRound2,
    ],
  };
}

/// One line for this moment, stable for (battleId, roundNo), and never
/// [previousLine] when the group has another line.
String pickBattleBanterLine(
  AppLocalizations l10n,
  BattleBanterMoment moment, {
  required String battleId,
  required int roundNo,
  String? previousLine,
}) {
  final lines = battleBanterLinesOf(l10n, moment);
  var index = _stableHash('$battleId:$roundNo') % lines.length;
  if (lines.length > 1 && lines[index] == previousLine) {
    index = (index + 1) % lines.length;
  }
  return lines[index];
}

/// FNV-1a 32-bit over the UTF-16 code units, so the pick never changes
/// between runs (unlike [String.hashCode]).
int _stableHash(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
