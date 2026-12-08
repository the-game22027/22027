import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What one round of [gameType] is, in words, under its name in the room setup.
String describeRoundUnit(GameType gameType, AppLocalizations l10n) =>
    switch (gameType) {
      GameType.buzzer => l10n.roomUnitBuzzer,
      GameType.whoIsPlayer || GameType.career => l10n.roomUnitWhoIsPlayer,
      GameType.grid => l10n.roomUnitGrid,
      GameType.vault => l10n.roomUnitVault,
      GameType.mines => l10n.roomUnitMines,
      GameType.auction => l10n.roomUnitAuction,
      GameType.hex => l10n.roomUnitHex,
      GameType.lineup => l10n.roomUnitLineup,
      GameType.oneTwo => l10n.roomUnitOneTwo,
      GameType.bridge => l10n.roomUnitBridge,
      GameType.thread => l10n.roomUnitThread,
      GameType.highPress => l10n.roomUnitHighPress,
      GameType.radar => l10n.roomUnitRadar,
      GameType.exclusive => l10n.roomUnitExclusive,
      GameType.whoHolds => l10n.roomUnitWhoHolds,
      GameType.forged => l10n.roomUnitForged,
      GameType.siege => l10n.roomUnitSiege,
      GameType.imposter => l10n.roomUnitImposter,
      GameType.unknown => '',
    };
