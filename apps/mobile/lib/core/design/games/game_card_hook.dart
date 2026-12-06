import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The short line under a game's name on the play home card (artboard `PlayHomeNext`); the longer
/// tagline belongs to the game's guide.
String describeGameCardHook(GameType gameType, AppLocalizations l10n) =>
    switch (gameType) {
      GameType.buzzer => l10n.playCardHookBuzzer,
      GameType.whoIsPlayer => l10n.playCardHookWhoIsPlayer,
      GameType.grid => l10n.playCardHookGrid,
      GameType.vault => l10n.playCardHookVault,
      GameType.mines => l10n.playCardHookMines,
      GameType.auction => l10n.playCardHookAuction,
      GameType.hex => l10n.playCardHookHex,
      GameType.lineup => l10n.playCardHookLineup,
      GameType.oneTwo => l10n.playCardHookOneTwo,
      GameType.bridge => l10n.playCardHookBridge,
      GameType.thread => l10n.playCardHookThread,
      GameType.highPress => l10n.playCardHookHighPress,
      GameType.radar => l10n.playCardHookRadar,
      GameType.exclusive => l10n.playCardHookExclusive,
      GameType.whoHolds => l10n.playCardHookWhoHolds,
      GameType.forged => l10n.playCardHookForged,
      GameType.siege => l10n.playCardHookSiege,
      GameType.imposter ||
      GameType.career ||
      GameType.unknown => l10n.playCardHookImposter,
    };
