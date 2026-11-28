import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_category_format.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_notice_banner.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Builds the live [MinesBanner] for a server-judged [MinesSaidAnswer].
MinesBanner? buildMinesAnswerBanner({
  required MinesSaidAnswer said,
  required MinesRound round,
  required BattleState battle,
  required AppLocalizations l10n,
}) {
  final isMe = said.participantId == battle.youParticipantId;
  final rival = findRivalPlayer(battle)?.displayName ?? '';
  final name = said.player?.name ?? l10n.minesFeedUnknownPlayer;
  final cat = formatMinesCategory(round.criteria, l10n);
  return switch (said.outcome) {
    MinesAnswerOutcome.mine when isMe => MinesBanner(
      kind: MinesBannerKind.boom,
      title: l10n.minesBannerBoomTitle(name, rival),
      body: l10n.minesBannerBoomBody(rival),
    ),
    MinesAnswerOutcome.mine => MinesBanner(
      kind: MinesBannerKind.radarClear,
      title: l10n.minesBannerRivalBoomTitle(rival, name),
      body: l10n.minesBannerRivalBoomBody,
    ),
    MinesAnswerOutcome.timeout when isMe => MinesBanner(
      kind: MinesBannerKind.red,
      title: l10n.minesBannerTimeoutTitle,
      body: l10n.minesBannerTimeoutBody(rival),
    ),
    MinesAnswerOutcome.wrong when isMe => MinesBanner(
      kind: MinesBannerKind.red,
      title: l10n.minesBannerWrongTitle(name, cat),
      body: l10n.minesBannerWrongBody,
    ),
    MinesAnswerOutcome.repeated when isMe => MinesBanner(
      kind: MinesBannerKind.red,
      title: l10n.minesBannerRepeatedTitle(name),
      body: l10n.minesBannerWrongBody,
    ),
    _ => null,
  };
}

/// Builds the private [MinesBanner] for your [MineScanResult].
MinesBanner buildMinesScanBanner({
  required MineScanResult scan,
  required String? scannedText,
  required int costSeconds,
  required AppLocalizations l10n,
}) {
  if (scan == MineScanResult.mine) {
    return MinesBanner(
      kind: MinesBannerKind.radarMine,
      title: scannedText == null
          ? l10n.minesBannerScanMineGenericTitle
          : l10n.minesBannerScanMineTitle(scannedText),
      body: l10n.minesBannerScanMineBody(costSeconds),
    );
  }
  return MinesBanner(
    kind: MinesBannerKind.radarClear,
    title: l10n.minesBannerScanClearTitle,
    body: l10n.minesBannerScanClearBody(costSeconds),
  );
}

/// Banner for a rejected bury, or null when the rejection needs no banner.
MinesBanner? buildMinesBuryRejectionBanner({
  required BattleCommandResult result,
  required String text,
  required String category,
  required AppLocalizations l10n,
}) {
  if (result case BattleCommandRejected(code: 'NOT_IN_CATEGORY')) {
    return MinesBanner(
      kind: MinesBannerKind.red,
      title: l10n.minesBannerWrongTitle(text, category),
      body: l10n.minesBuryWrongBody,
    );
  }
  if (result case BattleCommandRejected(code: 'ALREADY_BURIED')) {
    return MinesBanner(
      kind: MinesBannerKind.red,
      title: l10n.minesBuryDuplicateTitle(text),
      body: l10n.minesBuryDuplicateBody,
    );
  }
  return null;
}

/// Banner shown when you try to name your own mine.
MinesBanner buildMinesOwnMineBanner({
  required String text,
  required AppLocalizations l10n,
}) {
  return MinesBanner(
    kind: MinesBannerKind.own,
    title: l10n.minesBannerOwnMineTitle(text),
    body: l10n.minesBannerOwnMineBody,
  );
}
